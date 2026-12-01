# API coverage

The tables use the documented route versions and identify the public method and offline fixture or test for each operation.
Response types are the values inside `BrainzResponse`. Fixture links show representative JSON from the offline contract tests.

## MusicBrainz

[Official reference](https://musicbrainz.org/doc/MusicBrainz_API)

| Route | Swift method | Authentication | Response / test |
| --- | --- | --- | --- |
| `GET /ws/2/area/5b11f4ce-a62d-471e-81fc-a69a8278c7da` | `lookup` | Optional Bearer | `MusicBrainz.Area` · [fixture](../Tests/BrainzKitTests/Fixtures/mb-Area.json) |
| `GET /ws/2/artist/5b11f4ce-a62d-471e-81fc-a69a8278c7da` | `lookup` | Optional Bearer | `MusicBrainz.Artist` · [fixture](../Tests/BrainzKitTests/Fixtures/mb-Artist.json) |
| `GET /ws/2/event/5b11f4ce-a62d-471e-81fc-a69a8278c7da` | `lookup` | Optional Bearer | `MusicBrainz.Event` · [fixture](../Tests/BrainzKitTests/Fixtures/mb-Event.json) |
| `GET /ws/2/genre/5b11f4ce-a62d-471e-81fc-a69a8278c7da` | `lookup` | Optional Bearer | `MusicBrainz.Genre` · [fixture](../Tests/BrainzKitTests/Fixtures/mb-Genre.json) |
| `GET /ws/2/instrument/5b11f4ce-a62d-471e-81fc-a69a8278c7da` | `lookup` | Optional Bearer | `MusicBrainz.Instrument` · [fixture](../Tests/BrainzKitTests/Fixtures/mb-Instrument.json) |
| `GET /ws/2/label/5b11f4ce-a62d-471e-81fc-a69a8278c7da` | `lookup` | Optional Bearer | `MusicBrainz.Label` · [fixture](../Tests/BrainzKitTests/Fixtures/mb-Label.json) |
| `GET /ws/2/place/5b11f4ce-a62d-471e-81fc-a69a8278c7da` | `lookup` | Optional Bearer | `MusicBrainz.Place` · [fixture](../Tests/BrainzKitTests/Fixtures/mb-Place.json) |
| `GET /ws/2/recording/5b11f4ce-a62d-471e-81fc-a69a8278c7da` | `lookup` | Optional Bearer | `MusicBrainz.Recording` · [fixture](../Tests/BrainzKitTests/Fixtures/mb-Recording.json) |
| `GET /ws/2/release/5b11f4ce-a62d-471e-81fc-a69a8278c7da` | `lookup` | Optional Bearer | `MusicBrainz.Release` · [fixture](../Tests/BrainzKitTests/Fixtures/mb-Release.json) |
| `GET /ws/2/release-group/5b11f4ce-a62d-471e-81fc-a69a8278c7da` | `lookup` | Optional Bearer | `MusicBrainz.ReleaseGroup` · [fixture](../Tests/BrainzKitTests/Fixtures/mb-ReleaseGroup.json) |
| `GET /ws/2/series/5b11f4ce-a62d-471e-81fc-a69a8278c7da` | `lookup` | Optional Bearer | `MusicBrainz.Series` · [fixture](../Tests/BrainzKitTests/Fixtures/mb-Series.json) |
| `GET /ws/2/work/5b11f4ce-a62d-471e-81fc-a69a8278c7da` | `lookup` | Optional Bearer | `MusicBrainz.Work` · [fixture](../Tests/BrainzKitTests/Fixtures/mb-Work.json) |
| `GET /ws/2/url/5b11f4ce-a62d-471e-81fc-a69a8278c7da` | `lookup` | Optional Bearer | `MusicBrainz.URLResource` · [fixture](../Tests/BrainzKitTests/Fixtures/mb-URLResource.json) |
| `GET /ws/2/collection/5b11f4ce-a62d-471e-81fc-a69a8278c7da` | `lookup` | Optional Bearer | `MusicBrainz.Collection` · [fixture](../Tests/BrainzKitTests/Fixtures/mb-Collection.json) |
| `GET /ws/2/area` | `search` | Optional Bearer | `MusicBrainz.Page<MusicBrainz.Area>` · [fixture](../Tests/BrainzKitTests/Fixtures/mb-search-Area.json) |
| `GET /ws/2/artist` | `search` | Optional Bearer | `MusicBrainz.Page<MusicBrainz.Artist>` · [fixture](../Tests/BrainzKitTests/Fixtures/mb-search-Artist.json) |
| `GET /ws/2/event` | `search` | Optional Bearer | `MusicBrainz.Page<MusicBrainz.Event>` · [fixture](../Tests/BrainzKitTests/Fixtures/mb-search-Event.json) |
| `GET /ws/2/instrument` | `search` | Optional Bearer | `MusicBrainz.Page<MusicBrainz.Instrument>` · [fixture](../Tests/BrainzKitTests/Fixtures/mb-search-Instrument.json) |
| `GET /ws/2/label` | `search` | Optional Bearer | `MusicBrainz.Page<MusicBrainz.Label>` · [fixture](../Tests/BrainzKitTests/Fixtures/mb-search-Label.json) |
| `GET /ws/2/place` | `search` | Optional Bearer | `MusicBrainz.Page<MusicBrainz.Place>` · [fixture](../Tests/BrainzKitTests/Fixtures/mb-search-Place.json) |
| `GET /ws/2/recording` | `search` | Optional Bearer | `MusicBrainz.Page<MusicBrainz.Recording>` · [fixture](../Tests/BrainzKitTests/Fixtures/mb-search-Recording.json) |
| `GET /ws/2/release` | `search` | Optional Bearer | `MusicBrainz.Page<MusicBrainz.Release>` · [fixture](../Tests/BrainzKitTests/Fixtures/mb-search-Release.json) |
| `GET /ws/2/release-group` | `search` | Optional Bearer | `MusicBrainz.Page<MusicBrainz.ReleaseGroup>` · [fixture](../Tests/BrainzKitTests/Fixtures/mb-search-ReleaseGroup.json) |
| `GET /ws/2/series` | `search` | Optional Bearer | `MusicBrainz.Page<MusicBrainz.Series>` · [fixture](../Tests/BrainzKitTests/Fixtures/mb-search-Series.json) |
| `GET /ws/2/work` | `search` | Optional Bearer | `MusicBrainz.Page<MusicBrainz.Work>` · [fixture](../Tests/BrainzKitTests/Fixtures/mb-search-Work.json) |
| `GET /ws/2/annotation` | `search` | Optional Bearer | `MusicBrainz.Page<MusicBrainz.Annotation>` · [fixture](../Tests/BrainzKitTests/Fixtures/mb-search-Annotation.json) |
| `GET /ws/2/cdstub` | `search` | Optional Bearer | `MusicBrainz.Page<MusicBrainz.CDStub>` · [fixture](../Tests/BrainzKitTests/Fixtures/mb-search-CDStub.json) |
| `GET /ws/2/tag` | `search` | Optional Bearer | `MusicBrainz.Page<MusicBrainz.Tag>` · [fixture](../Tests/BrainzKitTests/Fixtures/mb-search-Tag.json) |
| `GET /ws/2/area` | `browse` | Optional Bearer | `MusicBrainz.Page<MusicBrainz.Area>` · [fixture](../Tests/BrainzKitTests/Fixtures/mb-browse-Area.json) |
| `GET /ws/2/artist` | `browse` | Optional Bearer | `MusicBrainz.Page<MusicBrainz.Artist>` · [fixture](../Tests/BrainzKitTests/Fixtures/mb-browse-Artist.json) |
| `GET /ws/2/event` | `browse` | Optional Bearer | `MusicBrainz.Page<MusicBrainz.Event>` · [fixture](../Tests/BrainzKitTests/Fixtures/mb-browse-Event.json) |
| `GET /ws/2/genre` | `browse` | Optional Bearer | `MusicBrainz.Page<MusicBrainz.Genre>` · [fixture](../Tests/BrainzKitTests/Fixtures/mb-browse-Genre.json) |
| `GET /ws/2/instrument` | `browse` | Optional Bearer | `MusicBrainz.Page<MusicBrainz.Instrument>` · [fixture](../Tests/BrainzKitTests/Fixtures/mb-browse-Instrument.json) |
| `GET /ws/2/label` | `browse` | Optional Bearer | `MusicBrainz.Page<MusicBrainz.Label>` · [fixture](../Tests/BrainzKitTests/Fixtures/mb-browse-Label.json) |
| `GET /ws/2/place` | `browse` | Optional Bearer | `MusicBrainz.Page<MusicBrainz.Place>` · [fixture](../Tests/BrainzKitTests/Fixtures/mb-browse-Place.json) |
| `GET /ws/2/recording` | `browse` | Optional Bearer | `MusicBrainz.Page<MusicBrainz.Recording>` · [fixture](../Tests/BrainzKitTests/Fixtures/mb-browse-Recording.json) |
| `GET /ws/2/release` | `browse` | Optional Bearer | `MusicBrainz.Page<MusicBrainz.Release>` · [fixture](../Tests/BrainzKitTests/Fixtures/mb-browse-Release.json) |
| `GET /ws/2/release-group` | `browse` | Optional Bearer | `MusicBrainz.Page<MusicBrainz.ReleaseGroup>` · [fixture](../Tests/BrainzKitTests/Fixtures/mb-browse-ReleaseGroup.json) |
| `GET /ws/2/series` | `browse` | Optional Bearer | `MusicBrainz.Page<MusicBrainz.Series>` · [fixture](../Tests/BrainzKitTests/Fixtures/mb-browse-Series.json) |
| `GET /ws/2/work` | `browse` | Optional Bearer | `MusicBrainz.Page<MusicBrainz.Work>` · [fixture](../Tests/BrainzKitTests/Fixtures/mb-browse-Work.json) |
| `GET /ws/2/collection` | `browse` | Optional Bearer | `MusicBrainz.Page<MusicBrainz.Collection>` · [fixture](../Tests/BrainzKitTests/Fixtures/mb-browse-Collection.json) |
| `GET /ws/2/genre/all` | `allGenres` | Optional Bearer | `MusicBrainz.Page<MusicBrainz.Genre>` · [fixture](../Tests/BrainzKitTests/Fixtures/mb-genres.json) |
| `GET /ws/2/discid/disc-id` | `disc` | Optional Bearer | `MusicBrainz.DiscLookup` · [fixture](../Tests/BrainzKitTests/Fixtures/mb-Disc.json) |
| `GET /ws/2/isrc/USABC1234567` | `recordings` | Optional Bearer | `MusicBrainz.ISRCResult` · [fixture](../Tests/BrainzKitTests/Fixtures/mb-isrc.json) |
| `GET /ws/2/iswc/T-123.456.789-0` | `works` | Optional Bearer | `MusicBrainz.ISWCResult` · [fixture](../Tests/BrainzKitTests/Fixtures/mb-iswc.json) |
| `GET /ws/2/url` | `url` | Optional Bearer | `MusicBrainz.URLResource` · [fixture](../Tests/BrainzKitTests/Fixtures/mb-URLResource.json) |
| `GET /ws/2/url` | `urls` | Optional Bearer | `MusicBrainz.URLResults` · [fixture](../Tests/BrainzKitTests/Fixtures/mb-urls.json) |
| `GET /ws/2/collection/5b11f4ce-a62d-471e-81fc-a69a8278c7da/releases` | `collection` | Optional Bearer | `MusicBrainz.Collection` · [fixture](../Tests/BrainzKitTests/Fixtures/mb-Collection.json) |
| `GET /ws/2/tag` | `userTags` | Bearer | `MusicBrainz.UserTags` · [fixture](../Tests/BrainzKitTests/Fixtures/mb-user-tags.json) |
| `GET /ws/2/rating` | `userRating` | Bearer | `MusicBrainz.UserRatings` · [fixture](../Tests/BrainzKitTests/Fixtures/mb-user-rating.json) |
| `GET /ws/2/genre/all?fmt=txt` | `allGenreNames` | Optional Bearer | `String` · `BinaryTests.genreTextRepresentation` |

## CritiqueBrainz

[Official reference](https://critiquebrainz.readthedocs.io/api/endpoints.html)

| Route | Swift method | Authentication | Response / test |
| --- | --- | --- | --- |
| `GET /ws/1/review/languages` | `languages` | Optional Bearer | `CritiqueBrainz.Languages` · [fixture](../Tests/BrainzKitTests/Fixtures/cb-languages.json) |
| `GET /ws/1/review/` | `reviews` | Optional Bearer | `CritiqueBrainz.ReviewPage` · [fixture](../Tests/BrainzKitTests/Fixtures/cb-reviews.json) |
| `GET /ws/1/review/5b11f4ce-a62d-471e-81fc-a69a8278c7da` | `review` | Optional Bearer | `CritiqueBrainz.ReviewResponse` · [fixture](../Tests/BrainzKitTests/Fixtures/cb-review.json) |
| `GET /ws/1/reviews/` | `reviews` | Optional Bearer | `CritiqueBrainz.BatchReviews` · [fixture](../Tests/BrainzKitTests/Fixtures/cb-batch.json) |
| `GET /ws/1/review/5b11f4ce-a62d-471e-81fc-a69a8278c7da/revisions` | `revisions` | Optional Bearer | `CritiqueBrainz.Revisions` · [fixture](../Tests/BrainzKitTests/Fixtures/cb-revisions.json) |
| `GET /ws/1/review/5b11f4ce-a62d-471e-81fc-a69a8278c7da/revisions/1` | `revision` | Optional Bearer | `CritiqueBrainz.RevisionResponse` · [fixture](../Tests/BrainzKitTests/Fixtures/cb-revision.json) |
| `GET /ws/1/review/5b11f4ce-a62d-471e-81fc-a69a8278c7da/vote` | `vote` | Bearer | `CritiqueBrainz.VoteResponse` · [fixture](../Tests/BrainzKitTests/Fixtures/cb-vote.json) |
| `GET /ws/1/user/` | `users` | Optional Bearer | `CritiqueBrainz.UserPage` · [fixture](../Tests/BrainzKitTests/Fixtures/cb-users.json) |
| `GET /ws/1/user/5b11f4ce-a62d-471e-81fc-a69a8278c7da` | `user` | Optional Bearer | `CritiqueBrainz.UserResponse` · [fixture](../Tests/BrainzKitTests/Fixtures/cb-user.json) |
| `GET /ws/1/user/me` | `currentUser` | Bearer | `CritiqueBrainz.UserResponse` · [fixture](../Tests/BrainzKitTests/Fixtures/cb-user.json) |
| `GET /ws/1/user/me/reviews` | `currentUserReviews` | Bearer | `CritiqueBrainz.ReviewPage` · [fixture](../Tests/BrainzKitTests/Fixtures/cb-reviews.json) |
| `GET /ws/1/user/me/applications` | `applications` | Bearer | `CritiqueBrainz.Applications` · [fixture](../Tests/BrainzKitTests/Fixtures/cb-applications.json) |
| `GET /ws/1/user/me/tokens` | `tokens` | Bearer | `CritiqueBrainz.Tokens` · [fixture](../Tests/BrainzKitTests/Fixtures/cb-tokens.json) |

## BookBrainz

[Official reference](https://api.bookbrainz.org/1/docs/)

| Route | Swift method | Authentication | Response / test |
| --- | --- | --- | --- |
| `GET /1/author/5b11f4ce-a62d-471e-81fc-a69a8278c7da` | `author` | None | `BookBrainz.AuthorDetail` · [fixture](../Tests/BrainzKitTests/Fixtures/bb-AuthorDetail.json) |
| `GET /1/author/5b11f4ce-a62d-471e-81fc-a69a8278c7da/aliases` | `authorAliases` | None | `BookBrainz.Aliases` · [fixture](../Tests/BrainzKitTests/Fixtures/bb-Aliases.json) |
| `GET /1/author/5b11f4ce-a62d-471e-81fc-a69a8278c7da/identifiers` | `authorIdentifiers` | None | `BookBrainz.Identifiers` · [fixture](../Tests/BrainzKitTests/Fixtures/bb-Identifiers.json) |
| `GET /1/author/5b11f4ce-a62d-471e-81fc-a69a8278c7da/relationships` | `authorRelationships` | None | `BookBrainz.Relationships` · [fixture](../Tests/BrainzKitTests/Fixtures/bb-Relationships.json) |
| `GET /1/author` | `browseAuthors` | None | `BookBrainz.BrowsedAuthors` · [fixture](../Tests/BrainzKitTests/Fixtures/bb-BrowsedAuthors.json) |
| `GET /1/edition/5b11f4ce-a62d-471e-81fc-a69a8278c7da` | `edition` | None | `BookBrainz.EditionDetail` · [fixture](../Tests/BrainzKitTests/Fixtures/bb-EditionDetail.json) |
| `GET /1/edition/5b11f4ce-a62d-471e-81fc-a69a8278c7da/aliases` | `editionAliases` | None | `BookBrainz.Aliases` · [fixture](../Tests/BrainzKitTests/Fixtures/bb-Aliases.json) |
| `GET /1/edition/5b11f4ce-a62d-471e-81fc-a69a8278c7da/identifiers` | `editionIdentifiers` | None | `BookBrainz.Identifiers` · [fixture](../Tests/BrainzKitTests/Fixtures/bb-Identifiers.json) |
| `GET /1/edition/5b11f4ce-a62d-471e-81fc-a69a8278c7da/relationships` | `editionRelationships` | None | `BookBrainz.Relationships` · [fixture](../Tests/BrainzKitTests/Fixtures/bb-Relationships.json) |
| `GET /1/edition` | `browseEditions` | None | `BookBrainz.BrowsedEditions` · [fixture](../Tests/BrainzKitTests/Fixtures/bb-BrowsedEditions.json) |
| `GET /1/edition-group/5b11f4ce-a62d-471e-81fc-a69a8278c7da` | `editionGroup` | None | `BookBrainz.EditionGroupDetail` · [fixture](../Tests/BrainzKitTests/Fixtures/bb-EditionGroupDetail.json) |
| `GET /1/edition-group/5b11f4ce-a62d-471e-81fc-a69a8278c7da/aliases` | `editionGroupAliases` | None | `BookBrainz.Aliases` · [fixture](../Tests/BrainzKitTests/Fixtures/bb-Aliases.json) |
| `GET /1/edition-group/5b11f4ce-a62d-471e-81fc-a69a8278c7da/identifiers` | `editionGroupIdentifiers` | None | `BookBrainz.Identifiers` · [fixture](../Tests/BrainzKitTests/Fixtures/bb-Identifiers.json) |
| `GET /1/edition-group/5b11f4ce-a62d-471e-81fc-a69a8278c7da/relationships` | `editionGroupRelationships` | None | `BookBrainz.Relationships` · [fixture](../Tests/BrainzKitTests/Fixtures/bb-Relationships.json) |
| `GET /1/edition-group` | `browseEditionGroups` | None | `BookBrainz.BrowsedEditionGroups` · [fixture](../Tests/BrainzKitTests/Fixtures/bb-BrowsedEditionGroups.json) |
| `GET /1/publisher/5b11f4ce-a62d-471e-81fc-a69a8278c7da` | `publisher` | None | `BookBrainz.PublisherDetail` · [fixture](../Tests/BrainzKitTests/Fixtures/bb-PublisherDetail.json) |
| `GET /1/publisher/5b11f4ce-a62d-471e-81fc-a69a8278c7da/aliases` | `publisherAliases` | None | `BookBrainz.Aliases` · [fixture](../Tests/BrainzKitTests/Fixtures/bb-Aliases.json) |
| `GET /1/publisher/5b11f4ce-a62d-471e-81fc-a69a8278c7da/identifiers` | `publisherIdentifiers` | None | `BookBrainz.Identifiers` · [fixture](../Tests/BrainzKitTests/Fixtures/bb-Identifiers.json) |
| `GET /1/publisher/5b11f4ce-a62d-471e-81fc-a69a8278c7da/relationships` | `publisherRelationships` | None | `BookBrainz.Relationships` · [fixture](../Tests/BrainzKitTests/Fixtures/bb-Relationships.json) |
| `GET /1/publisher` | `browsePublishers` | None | `BookBrainz.BrowsedPublishers` · [fixture](../Tests/BrainzKitTests/Fixtures/bb-BrowsedPublishers.json) |
| `GET /1/series/5b11f4ce-a62d-471e-81fc-a69a8278c7da` | `series` | None | `BookBrainz.SeriesDetail` · [fixture](../Tests/BrainzKitTests/Fixtures/bb-SeriesDetail.json) |
| `GET /1/series/5b11f4ce-a62d-471e-81fc-a69a8278c7da/aliases` | `seriesAliases` | None | `BookBrainz.Aliases` · [fixture](../Tests/BrainzKitTests/Fixtures/bb-Aliases.json) |
| `GET /1/series/5b11f4ce-a62d-471e-81fc-a69a8278c7da/identifiers` | `seriesIdentifiers` | None | `BookBrainz.Identifiers` · [fixture](../Tests/BrainzKitTests/Fixtures/bb-Identifiers.json) |
| `GET /1/series/5b11f4ce-a62d-471e-81fc-a69a8278c7da/relationships` | `seriesRelationships` | None | `BookBrainz.Relationships` · [fixture](../Tests/BrainzKitTests/Fixtures/bb-Relationships.json) |
| `GET /1/series` | `browseSeries` | None | `BookBrainz.BrowsedSeries` · [fixture](../Tests/BrainzKitTests/Fixtures/bb-BrowsedSeries.json) |
| `GET /1/work/5b11f4ce-a62d-471e-81fc-a69a8278c7da` | `work` | None | `BookBrainz.WorkDetail` · [fixture](../Tests/BrainzKitTests/Fixtures/bb-WorkDetail.json) |
| `GET /1/work/5b11f4ce-a62d-471e-81fc-a69a8278c7da/aliases` | `workAliases` | None | `BookBrainz.Aliases` · [fixture](../Tests/BrainzKitTests/Fixtures/bb-Aliases.json) |
| `GET /1/work/5b11f4ce-a62d-471e-81fc-a69a8278c7da/identifiers` | `workIdentifiers` | None | `BookBrainz.Identifiers` · [fixture](../Tests/BrainzKitTests/Fixtures/bb-Identifiers.json) |
| `GET /1/work/5b11f4ce-a62d-471e-81fc-a69a8278c7da/relationships` | `workRelationships` | None | `BookBrainz.Relationships` · [fixture](../Tests/BrainzKitTests/Fixtures/bb-Relationships.json) |
| `GET /1/work` | `browseWorks` | None | `BookBrainz.BrowsedWorks` · [fixture](../Tests/BrainzKitTests/Fixtures/bb-BrowsedWorks.json) |
| `GET /1/search` | `search` | None | `BookBrainz.SearchResultModel` · [fixture](../Tests/BrainzKitTests/Fixtures/bb-SearchResultModel.json) |

## ListenBrainz

[Official reference](https://listenbrainz.readthedocs.io/en/latest/users/api/index.html)

| Route | Swift method | Authentication | Response / test |
| --- | --- | --- | --- |
| `GET /1/search/users/` | `searchUsers` | Optional Token | `ListenBrainz.UserSearch` · [fixture](../Tests/BrainzKitTests/Fixtures/lb-users.json) |
| `GET /1/user/listener/listens` | `listens` | Optional Token | `ListenBrainz.Envelope<ListenBrainz.ListensPayload>` · [fixture](../Tests/BrainzKitTests/Fixtures/lb-listens.json) |
| `GET /1/user/listener/listen-count` | `listenCount` | Optional Token | `ListenBrainz.Envelope<ListenBrainz.CountPayload>` · [fixture](../Tests/BrainzKitTests/Fixtures/lb-count.json) |
| `GET /1/user/listener/playing-now` | `playingNow` | Optional Token | `ListenBrainz.Envelope<ListenBrainz.ListensPayload>` · [fixture](../Tests/BrainzKitTests/Fixtures/lb-playing.json) |
| `GET /1/user/listener/similar-users` | `similarUsers` | Optional Token | `ListenBrainz.Envelope<[ListenBrainz.SimilarUser]>` · [fixture](../Tests/BrainzKitTests/Fixtures/lb-similar.json) |
| `GET /1/user/listener/services` | `services` | Token | `ListenBrainz.Services` · [fixture](../Tests/BrainzKitTests/Fixtures/lb-services.json) |
| `GET /1/user/listener/similar-to/other` | `similarity` | Optional Token | `ListenBrainz.Envelope<ListenBrainz.SimilarUser>?` · [fixture](../Tests/BrainzKitTests/Fixtures/lb-similarity.json) |
| `GET /1/validate-token` | `validateToken` | Token | `ListenBrainz.TokenValidation` · [fixture](../Tests/BrainzKitTests/Fixtures/lb-token.json) |
| `GET /1/latest-import` | `latestImport` | Optional Token | `ListenBrainz.LatestImport` · [fixture](../Tests/BrainzKitTests/Fixtures/lb-import.json) |
| `GET /1/export/list` | `exports` | Token | `[ListenBrainz.Export]` · [fixture](../Tests/BrainzKitTests/Fixtures/lb-exports.json) |
| `GET /1/export/3` | `export` | Token | `ListenBrainz.Export` · [fixture](../Tests/BrainzKitTests/Fixtures/lb-export.json) |
| `GET /1/user/listener/playlists` | `playlists` | Optional Token | `ListenBrainz.PlaylistPage` · [fixture](../Tests/BrainzKitTests/Fixtures/lb-playlists.json) |
| `GET /1/user/listener/playlists/createdfor` | `playlists` | Optional Token | `ListenBrainz.PlaylistPage` · [fixture](../Tests/BrainzKitTests/Fixtures/lb-playlists.json) |
| `GET /1/user/listener/playlists/collaborator` | `playlists` | Optional Token | `ListenBrainz.PlaylistPage` · [fixture](../Tests/BrainzKitTests/Fixtures/lb-playlists.json) |
| `GET /1/user/listener/playlists/recommendations` | `playlists` | Optional Token | `ListenBrainz.PlaylistPage` · [fixture](../Tests/BrainzKitTests/Fixtures/lb-playlists.json) |
| `GET /1/playlist/search` | `searchPlaylists` | Optional Token | `ListenBrainz.PlaylistPage` · [fixture](../Tests/BrainzKitTests/Fixtures/lb-playlists.json) |
| `GET /1/user/listener/playlists/search` | `searchPlaylists` | Optional Token | `ListenBrainz.PlaylistPage` · [fixture](../Tests/BrainzKitTests/Fixtures/lb-playlists.json) |
| `GET /1/playlist/5b11f4ce-a62d-471e-81fc-a69a8278c7da` | `playlist` | Optional Token | `ListenBrainz.PlaylistDocument` · [fixture](../Tests/BrainzKitTests/Fixtures/lb-playlist.json) |
| `GET /1/playlist/import/spotify` | `externalPlaylists` | Token | `[ListenBrainz.ExternalPlaylist]` · [fixture](../Tests/BrainzKitTests/Fixtures/lb-external-playlists.json) |
| `GET /1/playlist/spotify/external/tracks` | `externalPlaylistTracks` | Token | `ListenBrainz.PlaylistDocument` · [fixture](../Tests/BrainzKitTests/Fixtures/lb-playlist.json) |
| `GET /1/playlist/import/apple_music` | `externalPlaylists` | Token | `[ListenBrainz.ExternalPlaylist]` · [fixture](../Tests/BrainzKitTests/Fixtures/lb-external-playlists.json) |
| `GET /1/playlist/apple_music/external/tracks` | `externalPlaylistTracks` | Token | `ListenBrainz.PlaylistDocument` · [fixture](../Tests/BrainzKitTests/Fixtures/lb-playlist.json) |
| `GET /1/playlist/import/soundcloud` | `externalPlaylists` | Token | `[ListenBrainz.ExternalPlaylist]` · [fixture](../Tests/BrainzKitTests/Fixtures/lb-external-playlists.json) |
| `GET /1/playlist/soundcloud/external/tracks` | `externalPlaylistTracks` | Token | `ListenBrainz.PlaylistDocument` · [fixture](../Tests/BrainzKitTests/Fixtures/lb-playlist.json) |
| `POST /player/` | `player` | Optional Token | `ListenBrainz.PlaylistDocument` · [fixture](../Tests/BrainzKitTests/Fixtures/lb-playlist.json) |
| `POST /player/release/5b11f4ce-a62d-471e-81fc-a69a8278c7da/` | `player` | Optional Token | `ListenBrainz.PlaylistDocument` · [fixture](../Tests/BrainzKitTests/Fixtures/lb-playlist.json) |
| `GET /1/feedback/user/listener/get-feedback` | `userFeedback` | Optional Token | `ListenBrainz.FeedbackPage` · [fixture](../Tests/BrainzKitTests/Fixtures/lb-feedback.json) |
| `GET /1/feedback/recording/5b11f4ce-a62d-471e-81fc-a69a8278c7da/get-feedback-mbid` | `recordingFeedback` | Optional Token | `ListenBrainz.FeedbackPage` · [fixture](../Tests/BrainzKitTests/Fixtures/lb-feedback.json) |
| `GET /1/feedback/recording/5b11f4ce-a62d-471e-81fc-a69a8278c7da/get-feedback` | `recordingFeedback` | Optional Token | `ListenBrainz.FeedbackPage` · [fixture](../Tests/BrainzKitTests/Fixtures/lb-feedback.json) |
| `POST /1/feedback/user/listener/get-feedback-for-recordings` | `feedback` | Optional Token | `ListenBrainz.FeedbackPage` · [fixture](../Tests/BrainzKitTests/Fixtures/lb-feedback.json) |
| `GET /1/feedback/user/listener/get-feedback-for-recordings` | `feedback` | Optional Token | `ListenBrainz.FeedbackPage` · [fixture](../Tests/BrainzKitTests/Fixtures/lb-feedback.json) |
| `GET /1/pin/1` | `pin` | Optional Token | `ListenBrainz.PinResponse` · [fixture](../Tests/BrainzKitTests/Fixtures/lb-pin.json) |
| `GET /1/listener/pins` | `pins` | Optional Token | `ListenBrainz.PinPage` · [fixture](../Tests/BrainzKitTests/Fixtures/lb-pins.json) |
| `GET /1/listener/pins/following` | `followingPins` | Optional Token | `ListenBrainz.PinPage` · [fixture](../Tests/BrainzKitTests/Fixtures/lb-pins.json) |
| `GET /1/listener/pins/current` | `currentPin` | Optional Token | `ListenBrainz.PinResponse` · [fixture](../Tests/BrainzKitTests/Fixtures/lb-pin.json) |
| `GET /1/metadata/recording/` | `recordingMetadata` | Optional Token | `[String: ListenBrainz.Metadata]` · [fixture](../Tests/BrainzKitTests/Fixtures/lb-metadata.json) |
| `POST /1/metadata/recording/` | `recordingMetadata` | Optional Token | `[String: ListenBrainz.Metadata]` · [fixture](../Tests/BrainzKitTests/Fixtures/lb-metadata.json) |
| `GET /1/metadata/release_group/` | `releaseGroupMetadata` | Optional Token | `[String: ListenBrainz.Metadata]` · [fixture](../Tests/BrainzKitTests/Fixtures/lb-metadata.json) |
| `GET /1/metadata/artist/` | `artistMetadata` | Optional Token | `[ListenBrainz.MetadataArtist]` · [fixture](../Tests/BrainzKitTests/Fixtures/lb-artists.json) |
| `GET /1/metadata/lookup/` | `lookupRecording` | Token | `ListenBrainz.LookupResult` · [fixture](../Tests/BrainzKitTests/Fixtures/lb-lookup.json) |
| `POST /1/metadata/lookup/` | `lookupRecordings` | Token | `[ListenBrainz.LookupResult]` · [fixture](../Tests/BrainzKitTests/Fixtures/lb-lookups.json) |
| `GET /1/metadata/get_manual_mapping/` | `manualMapping` | Token | `ListenBrainz.ManualMappingResponse` · [fixture](../Tests/BrainzKitTests/Fixtures/lb-mapping.json) |
| `POST /1/popularity/recording` | `popularity` | Optional Token | `[ListenBrainz.Popularity]` · [fixture](../Tests/BrainzKitTests/Fixtures/lb-popularity.json) |
| `POST /1/popularity/artist` | `popularity` | Optional Token | `[ListenBrainz.Popularity]` · [fixture](../Tests/BrainzKitTests/Fixtures/lb-popularity.json) |
| `POST /1/popularity/release` | `popularity` | Optional Token | `[ListenBrainz.Popularity]` · [fixture](../Tests/BrainzKitTests/Fixtures/lb-popularity.json) |
| `POST /1/popularity/release-group` | `popularity` | Optional Token | `[ListenBrainz.Popularity]` · [fixture](../Tests/BrainzKitTests/Fixtures/lb-popularity.json) |
| `GET /1/popularity/top-recordings-for-artist/5b11f4ce-a62d-471e-81fc-a69a8278c7da` | `topRecordings` | Optional Token | `[ListenBrainz.PopularRecording]` · [fixture](../Tests/BrainzKitTests/Fixtures/lb-top-recordings.json) |
| `GET /1/popularity/top-release-groups-for-artist/5b11f4ce-a62d-471e-81fc-a69a8278c7da` | `topReleaseGroups` | Optional Token | `[ListenBrainz.Metadata]` · [fixture](../Tests/BrainzKitTests/Fixtures/lb-top-groups.json) |
| `GET /1/stats/user/listener/artists` | `statistics` | Optional Token | `ListenBrainz.Envelope<ListenBrainz.StatisticsPayload>?` · [fixture](../Tests/BrainzKitTests/Fixtures/lb-statistics.json) |
| `GET /1/stats/sitewide/artists` | `statistics` | Optional Token | `ListenBrainz.Envelope<ListenBrainz.StatisticsPayload>?` · [fixture](../Tests/BrainzKitTests/Fixtures/lb-statistics.json) |
| `GET /1/stats/user/listener/releases` | `statistics` | Optional Token | `ListenBrainz.Envelope<ListenBrainz.StatisticsPayload>?` · [fixture](../Tests/BrainzKitTests/Fixtures/lb-statistics.json) |
| `GET /1/stats/sitewide/releases` | `statistics` | Optional Token | `ListenBrainz.Envelope<ListenBrainz.StatisticsPayload>?` · [fixture](../Tests/BrainzKitTests/Fixtures/lb-statistics.json) |
| `GET /1/stats/user/listener/release-groups` | `statistics` | Optional Token | `ListenBrainz.Envelope<ListenBrainz.StatisticsPayload>?` · [fixture](../Tests/BrainzKitTests/Fixtures/lb-statistics.json) |
| `GET /1/stats/sitewide/release-groups` | `statistics` | Optional Token | `ListenBrainz.Envelope<ListenBrainz.StatisticsPayload>?` · [fixture](../Tests/BrainzKitTests/Fixtures/lb-statistics.json) |
| `GET /1/stats/user/listener/recordings` | `statistics` | Optional Token | `ListenBrainz.Envelope<ListenBrainz.StatisticsPayload>?` · [fixture](../Tests/BrainzKitTests/Fixtures/lb-statistics.json) |
| `GET /1/stats/sitewide/recordings` | `statistics` | Optional Token | `ListenBrainz.Envelope<ListenBrainz.StatisticsPayload>?` · [fixture](../Tests/BrainzKitTests/Fixtures/lb-statistics.json) |
| `GET /1/stats/user/listener/listening-activity` | `statistics` | Optional Token | `ListenBrainz.Envelope<ListenBrainz.StatisticsPayload>?` · [fixture](../Tests/BrainzKitTests/Fixtures/lb-statistics.json) |
| `GET /1/stats/sitewide/listening-activity` | `statistics` | Optional Token | `ListenBrainz.Envelope<ListenBrainz.StatisticsPayload>?` · [fixture](../Tests/BrainzKitTests/Fixtures/lb-statistics.json) |
| `GET /1/stats/user/listener/artist-activity` | `statistics` | Optional Token | `ListenBrainz.Envelope<ListenBrainz.StatisticsPayload>?` · [fixture](../Tests/BrainzKitTests/Fixtures/lb-statistics.json) |
| `GET /1/stats/sitewide/artist-activity` | `statistics` | Optional Token | `ListenBrainz.Envelope<ListenBrainz.StatisticsPayload>?` · [fixture](../Tests/BrainzKitTests/Fixtures/lb-statistics.json) |
| `GET /1/stats/user/listener/era-activity` | `statistics` | Optional Token | `ListenBrainz.Envelope<ListenBrainz.StatisticsPayload>?` · [fixture](../Tests/BrainzKitTests/Fixtures/lb-statistics.json) |
| `GET /1/stats/sitewide/era-activity` | `statistics` | Optional Token | `ListenBrainz.Envelope<ListenBrainz.StatisticsPayload>?` · [fixture](../Tests/BrainzKitTests/Fixtures/lb-statistics.json) |
| `GET /1/stats/user/listener/artist-evolution-activity` | `statistics` | Optional Token | `ListenBrainz.Envelope<ListenBrainz.StatisticsPayload>?` · [fixture](../Tests/BrainzKitTests/Fixtures/lb-statistics.json) |
| `GET /1/stats/sitewide/artist-evolution-activity` | `statistics` | Optional Token | `ListenBrainz.Envelope<ListenBrainz.StatisticsPayload>?` · [fixture](../Tests/BrainzKitTests/Fixtures/lb-statistics.json) |
| `GET /1/stats/user/listener/daily-activity` | `statistics` | Optional Token | `ListenBrainz.Envelope<ListenBrainz.StatisticsPayload>?` · [fixture](../Tests/BrainzKitTests/Fixtures/lb-statistics.json) |
| `GET /1/stats/user/listener/artist-map` | `statistics` | Optional Token | `ListenBrainz.Envelope<ListenBrainz.StatisticsPayload>?` · [fixture](../Tests/BrainzKitTests/Fixtures/lb-statistics.json) |
| `GET /1/stats/sitewide/artist-map` | `statistics` | Optional Token | `ListenBrainz.Envelope<ListenBrainz.StatisticsPayload>?` · [fixture](../Tests/BrainzKitTests/Fixtures/lb-statistics.json) |
| `GET /1/stats/user/listener/genre-activity` | `genreActivity` | Optional Token | `ListenBrainz.GenreActivityResponse` · [fixture](../Tests/BrainzKitTests/Fixtures/lb-genre.json) |
| `GET /1/stats/artist/5b11f4ce-a62d-471e-81fc-a69a8278c7da/listeners` | `listeners` | Optional Token | `ListenBrainz.Envelope<ListenBrainz.StatisticsPayload>?` · [fixture](../Tests/BrainzKitTests/Fixtures/lb-statistics.json) |
| `GET /1/stats/release-group/5b11f4ce-a62d-471e-81fc-a69a8278c7da/listeners` | `listeners` | Optional Token | `ListenBrainz.Envelope<ListenBrainz.StatisticsPayload>?` · [fixture](../Tests/BrainzKitTests/Fixtures/lb-statistics.json) |
| `GET /1/stats/user/listener/year-in-music` | `yearInMusic` | Optional Token | `ListenBrainz.Envelope<ListenBrainz.YearInMusic>?` · [fixture](../Tests/BrainzKitTests/Fixtures/lb-year.json) |
| `GET /1/stats/user/listener/year-in-music/2025` | `yearInMusic` | Optional Token | `ListenBrainz.Envelope<ListenBrainz.YearInMusic>?` · [fixture](../Tests/BrainzKitTests/Fixtures/lb-year.json) |
| `GET /1/stats/user/listener/year-in-music/legacy/2021` | `yearInMusic` | Optional Token | `ListenBrainz.Envelope<ListenBrainz.YearInMusic>?` · [fixture](../Tests/BrainzKitTests/Fixtures/lb-year.json) |
| `GET /1/cf/recommendation/user/listener/recording` | `recommendations` | Optional Token | `ListenBrainz.Envelope<ListenBrainz.RecommendationPayload>?` · [fixture](../Tests/BrainzKitTests/Fixtures/lb-recommendations.json) |
| `GET /1/recommendation/feedback/user/listener` | `recommendationFeedback` | Optional Token | `ListenBrainz.RecommendationFeedbackPage` · [fixture](../Tests/BrainzKitTests/Fixtures/lb-rec-feedback.json) |
| `GET /1/recommendation/feedback/user/listener/recordings` | `recommendationFeedback` | Optional Token | `ListenBrainz.RecommendationFeedbackPage` · [fixture](../Tests/BrainzKitTests/Fixtures/lb-rec-feedback.json) |
| `GET /1/user/listener/followers` | `followers` | Optional Token | `ListenBrainz.Followers` · [fixture](../Tests/BrainzKitTests/Fixtures/lb-followers.json) |
| `GET /1/user/listener/following` | `following` | Optional Token | `ListenBrainz.Followers` · [fixture](../Tests/BrainzKitTests/Fixtures/lb-following.json) |
| `GET /1/user/listener/feed/events` | `feed` | Token | `ListenBrainz.Envelope<ListenBrainz.Feed>` · [fixture](../Tests/BrainzKitTests/Fixtures/lb-feed.json) |
| `GET /1/user/listener/feed/events/listens/following` | `feed` | Token | `ListenBrainz.Envelope<ListenBrainz.Feed>` · [fixture](../Tests/BrainzKitTests/Fixtures/lb-feed.json) |
| `GET /1/user/listener/feed/events/listens/similar` | `feed` | Token | `ListenBrainz.Envelope<ListenBrainz.Feed>` · [fixture](../Tests/BrainzKitTests/Fixtures/lb-feed.json) |
| `GET /1/user/listener/feed/events/1` | `feedEvent` | Token | `ListenBrainz.Envelope<ListenBrainz.Feed>` · [fixture](../Tests/BrainzKitTests/Fixtures/lb-feed.json) |
| `GET /1/lb-radio/tags` | `radio` | Optional Token | `[ListenBrainz.RadioRecording]` · [fixture](../Tests/BrainzKitTests/Fixtures/lb-radio-tags.json) |
| `GET /1/lb-radio/artist/5b11f4ce-a62d-471e-81fc-a69a8278c7da` | `radio` | Optional Token | `[String: [ListenBrainz.RadioRecording]]` · [fixture](../Tests/BrainzKitTests/Fixtures/lb-radio-artist.json) |
| `GET /1/explore/lb-radio` | `radio` | Optional Token | `ListenBrainz.Envelope<ListenBrainz.RadioPayload>` · [fixture](../Tests/BrainzKitTests/Fixtures/lb-radio-prompt.json) |
| `GET /1/user/listener/fresh_releases` | `freshReleases` | Optional Token | `ListenBrainz.Envelope<ListenBrainz.FreshReleases>` · [fixture](../Tests/BrainzKitTests/Fixtures/lb-fresh.json) |
| `GET /1/explore/fresh-releases/` | `freshReleases` | Optional Token | `ListenBrainz.Envelope<ListenBrainz.FreshReleases>` · [fixture](../Tests/BrainzKitTests/Fixtures/lb-fresh.json) |
| `GET /1/explore/color/aabbcc` | `releases` | Optional Token | `ListenBrainz.Envelope<ListenBrainz.ColorPayload>` · [fixture](../Tests/BrainzKitTests/Fixtures/lb-color.json) |
| `GET /1/donors/recent` | `donors` | Optional Token | `[ListenBrainz.Donor]` · [fixture](../Tests/BrainzKitTests/Fixtures/lb-donors.json) |
| `GET /1/donors/biggest` | `donors` | Optional Token | `[ListenBrainz.Donor]` · [fixture](../Tests/BrainzKitTests/Fixtures/lb-donors.json) |
| `GET /1/donors/all-flairs` | `flairs` | Optional Token | `[String: ListenBrainz.Flair]` · [fixture](../Tests/BrainzKitTests/Fixtures/lb-flairs.json) |
| `GET /1/status/get-dump-info` | `dumpInfo` | Optional Token | `ListenBrainz.DumpInfo` · [fixture](../Tests/BrainzKitTests/Fixtures/lb-dump.json) |
| `GET /1/status/service-status` | `serviceStatus` | Optional Token | `ListenBrainz.ServiceStatus` · [fixture](../Tests/BrainzKitTests/Fixtures/lb-status.json) |
| `GET /1/status/playlist-status` | `playlistStatus` | Optional Token | `ListenBrainz.PlaylistStatus` · [fixture](../Tests/BrainzKitTests/Fixtures/lb-playlist-status.json) |
| `GET /1/export/{id}/download` | `downloadExport` | Token | `File URL (ZIP)` · `CoreTests.exportsDownloadWithoutOverwriting` |
| `GET /1/playlist/{id}/xspf` | `playlistXSPF` | Optional Token | `BinaryPayload` · `BinaryTests.endpoint` |
| `POST /1/art/grid/` | `artGrid` | Optional Token | `BinaryPayload` · `BinaryTests.endpoint` |
| `GET /1/art/grid-stats/{user}/{range}/{dimension}/{layout}/{size}` | `statisticsArt` | Optional Token | `BinaryPayload` · `BinaryTests.endpoint` |
| `GET /1/art/artist-grid/{id}/{dimension}/{layout}/{size}` | `artistArt` | Optional Token | `BinaryPayload` · `BinaryTests.endpoint` |
| `GET /1/art/{name}/{user}/{range}/{size}` | `customArt` | Optional Token | `BinaryPayload` · `BinaryTests.endpoint` |
| `GET /1/art/year-in-music/{year}/{user}` | `yearInMusicArt` | Optional Token | `BinaryPayload?` · `BinaryTests.yearArtAndEmptyYearArt` |
| `POST /1/art/playlist/{id}/{dimension}/{layout}` | `playlistArt` | Optional Token | `BinaryPayload` · `BinaryTests.endpoint` |
| `GET /1/art/playlist/{id}/opengraph/` | `playlistOpenGraph` | Optional Token | `BinaryPayload` · `BinaryTests.endpoint` |
| `POST /1/submit-listens` | `submitListen, submitPlayingNow, importListens` | Token | `SubmissionResult` · `SubmissionTests.threeSubmissionModes` |

BookBrainz uses the [pinned OpenAPI 0.2.0 schema](Schemas/BookBrainz.json). The schema references an undefined
`BrowsedEditions` response. The Swift generator supplies the `bbid` and `editions` envelope from the
[BookBrainz edition route](https://github.com/metabrainz/bookbrainz-site/blob/master/src/api/routes/edition.js).

ListenBrainz includes query POSTs and generated art and playlists. Export listing, status, and ZIP downloads cover existing jobs.
The settings reference contains write operations. Website HTML, export creation and deletion, and other publishing operations are outside the package scope.
