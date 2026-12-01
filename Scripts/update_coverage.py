#!/usr/bin/env python3
"""Render the endpoint coverage table from the checked-in request contracts."""
import json
import re
from pathlib import Path

root = Path(__file__).resolve().parents[1]
contracts = json.loads((root / "Documentation/Schemas/RequestContracts.json").read_text())
services = {
    "mb": ("MusicBrainz", "https://musicbrainz.org/doc/MusicBrainz_API", "/ws/2"),
    "cb": ("CritiqueBrainz", "https://critiquebrainz.readthedocs.io/api/endpoints.html", "/ws/1"),
    "bb": ("BookBrainz", "https://api.bookbrainz.org/1/docs/", "/1"),
    "lb": ("ListenBrainz", "https://listenbrainz.readthedocs.io/en/latest/users/api/index.html", ""),
}
supplemental = {
    "mb": [
        ("GET genre/all?fmt=txt", "allGenreNames", "Optional Bearer", "String", "BinaryTests.genreTextRepresentation"),
    ],
    "lb": [
        ("GET 1/export/{id}/download", "downloadExport", "Token", "File URL (ZIP)", "CoreTests.exportsDownloadWithoutOverwriting"),
        ("GET 1/playlist/{id}/xspf", "playlistXSPF", "Optional Token", "BinaryPayload", "BinaryTests.endpoint"),
        ("POST 1/art/grid/", "artGrid", "Optional Token", "BinaryPayload", "BinaryTests.endpoint"),
        ("GET 1/art/grid-stats/{user}/{range}/{dimension}/{layout}/{size}", "statisticsArt", "Optional Token", "BinaryPayload", "BinaryTests.endpoint"),
        ("GET 1/art/artist-grid/{id}/{dimension}/{layout}/{size}", "artistArt", "Optional Token", "BinaryPayload", "BinaryTests.endpoint"),
        ("GET 1/art/{name}/{user}/{range}/{size}", "customArt", "Optional Token", "BinaryPayload", "BinaryTests.endpoint"),
        ("GET 1/art/year-in-music/{year}/{user}", "yearInMusicArt", "Optional Token", "BinaryPayload?", "BinaryTests.yearArtAndEmptyYearArt"),
        ("POST 1/art/playlist/{id}/{dimension}/{layout}", "playlistArt", "Optional Token", "BinaryPayload", "BinaryTests.endpoint"),
        ("GET 1/art/playlist/{id}/opengraph/", "playlistOpenGraph", "Optional Token", "BinaryPayload", "BinaryTests.endpoint"),
        ("POST 1/submit-listens", "submitListen, submitPlayingNow, importListens", "Token", "SubmissionResult", "SubmissionTests.threeSubmissionModes"),
    ],
}

def response_type(service, method, call):
    source = "\n".join(path.read_text() for path in (root / f"Sources/{service}Kit").glob("*.swift"))
    candidates = re.findall(
        rf"public func {method}(?:<[^>]+>)?\s*\((.*?)\)\s*async throws -> BrainzResponse<([^\n]+)>\s*\{{",
        source,
        flags=re.DOTALL,
    )
    if method in {"reviews", "radio", "player"}:
        first_label = call.split("(", 1)[1].split(":", 1)[0]
        if method == "reviews" and first_label == ")":
            first_label = "filter"
        candidates = [
            (parameters, result) for parameters, result in candidates
            if parameters.strip().startswith(first_label + ":")
        ]
    results = {result for _, result in candidates}
    if len(results) != 1:
        raise ValueError(f"Expected one response type for {call}: {results}")
    result = results.pop()
    if method in {"lookup", "search", "browse"} and service == "MusicBrainz":
        item = re.search(r"(MusicBrainz\.\w+)\.self", call)[1]
        result = re.sub(r"\bItem\b", item, result)
    return result

lines = [
    "# API coverage", "",
    "The tables use the documented route versions and identify the public method and offline fixture or test for each operation.",
    "Response types are the values inside `BrainzResponse`. Fixture links show representative JSON from the offline contract tests.", "",
]
for code, (name, reference, prefix) in services.items():
    lines += [f"## {name}", "", f"[Official reference]({reference})", "",
              "| Route | Swift method | Authentication | Response / test |",
              "| --- | --- | --- | --- |"]
    for contract in contracts:
        if contract["service"] != code:
            continue
        fixture = contract["fixture"]
        method = re.match(r"c\.\w+\.(\w+)\(", contract["call"])[1]
        auth = contract["auth"] or {"mb": "Optional Bearer", "cb": "Optional Bearer", "bb": "None", "lb": "Optional Token"}[code]
        path = f'{prefix}/{contract["path"]}'
        result = response_type(name, method, contract["call"])
        lines.append(f'| `{contract["method"]} {path}` | `{method}` | {auth} | '
                     f'`{result}` · [fixture](../Tests/BrainzKitTests/Fixtures/{fixture}.json) |')
    for route, method, auth, response, test in supplemental.get(code, []):
        verb, path = route.split(" ", 1)
        lines.append(f"| `{verb} {prefix}/{path}` | `{method}` | {auth} | `{response}` · `{test}` |")
    lines.append("")
lines += [
    "BookBrainz uses the [pinned OpenAPI 0.2.0 schema](Schemas/BookBrainz.json). The schema references an undefined",
    "`BrowsedEditions` response. The Swift generator supplies the `bbid` and `editions` envelope from the",
    "[BookBrainz edition route](https://github.com/metabrainz/bookbrainz-site/blob/master/src/api/routes/edition.js).", "",
    "ListenBrainz includes query POSTs and generated art and playlists. Export listing, status, and ZIP downloads cover existing jobs.",
    "The settings reference contains write operations. Website HTML, export creation and deletion, and other publishing operations are outside the package scope.", "",
]
(root / "Documentation/EndpointCoverage.md").write_text("\n".join(lines))
