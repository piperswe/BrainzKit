import Foundation

extension MusicBrainz.Area: MusicBrainzResource {
    public static let resource = "area"
}
extension MusicBrainz.Artist: MusicBrainzResource {
    public static let resource = "artist"
}
extension MusicBrainz.Event: MusicBrainzResource {
    public static let resource = "event"
}
extension MusicBrainz.Genre: MusicBrainzResource {
    public static let resource = "genre"
}
extension MusicBrainz.Instrument: MusicBrainzResource {
    public static let resource = "instrument"
}
extension MusicBrainz.Label: MusicBrainzResource {
    public static let resource = "label"
}
extension MusicBrainz.Place: MusicBrainzResource {
    public static let resource = "place"
}
extension MusicBrainz.Recording: MusicBrainzResource {
    public static let resource = "recording"
}
extension MusicBrainz.Release: MusicBrainzResource {
    public static let resource = "release"
}
extension MusicBrainz.ReleaseGroup: MusicBrainzResource {
    public static let resource = "release-group"
}
extension MusicBrainz.Series: MusicBrainzResource {
    public static let resource = "series"
}
extension MusicBrainz.Work: MusicBrainzResource {
    public static let resource = "work"
}
extension MusicBrainz.URLResource: MusicBrainzResource {
    public static let resource = "url"
}
extension MusicBrainz.Collection: MusicBrainzResource {
    public static let resource = "collection"
}
extension MusicBrainz.Annotation: MusicBrainzResource {
    public static let resource = "annotation"
}
extension MusicBrainz.CDStub: MusicBrainzResource {
    public static let resource = "cdstub"
}
extension MusicBrainz.Tag: MusicBrainzResource {
    public static let resource = "tag"
}

extension MusicBrainzClient {
    public func area(id: String, options: MusicBrainz.Options = .init()) async throws -> BrainzResponse<MusicBrainz.Area> {
        try await lookup(MusicBrainz.Area.self, id: id, options: options)
    }
    public func artist(id: String, options: MusicBrainz.Options = .init()) async throws -> BrainzResponse<MusicBrainz.Artist> {
        try await lookup(MusicBrainz.Artist.self, id: id, options: options)
    }
    public func event(id: String, options: MusicBrainz.Options = .init()) async throws -> BrainzResponse<MusicBrainz.Event> {
        try await lookup(MusicBrainz.Event.self, id: id, options: options)
    }
    public func genre(id: String, options: MusicBrainz.Options = .init()) async throws -> BrainzResponse<MusicBrainz.Genre> {
        try await lookup(MusicBrainz.Genre.self, id: id, options: options)
    }
    public func instrument(id: String, options: MusicBrainz.Options = .init()) async throws -> BrainzResponse<MusicBrainz.Instrument> {
        try await lookup(MusicBrainz.Instrument.self, id: id, options: options)
    }
    public func label(id: String, options: MusicBrainz.Options = .init()) async throws -> BrainzResponse<MusicBrainz.Label> {
        try await lookup(MusicBrainz.Label.self, id: id, options: options)
    }
    public func place(id: String, options: MusicBrainz.Options = .init()) async throws -> BrainzResponse<MusicBrainz.Place> {
        try await lookup(MusicBrainz.Place.self, id: id, options: options)
    }
    public func recording(id: String, options: MusicBrainz.Options = .init()) async throws -> BrainzResponse<MusicBrainz.Recording> {
        try await lookup(MusicBrainz.Recording.self, id: id, options: options)
    }
    public func release(id: String, options: MusicBrainz.Options = .init()) async throws -> BrainzResponse<MusicBrainz.Release> {
        try await lookup(MusicBrainz.Release.self, id: id, options: options)
    }
    public func releaseGroup(id: String, options: MusicBrainz.Options = .init()) async throws -> BrainzResponse<MusicBrainz.ReleaseGroup> {
        try await lookup(MusicBrainz.ReleaseGroup.self, id: id, options: options)
    }
    public func series(id: String, options: MusicBrainz.Options = .init()) async throws -> BrainzResponse<MusicBrainz.Series> {
        try await lookup(MusicBrainz.Series.self, id: id, options: options)
    }
    public func work(id: String, options: MusicBrainz.Options = .init()) async throws -> BrainzResponse<MusicBrainz.Work> {
        try await lookup(MusicBrainz.Work.self, id: id, options: options)
    }
    public func url(id: String, options: MusicBrainz.Options = .init()) async throws -> BrainzResponse<MusicBrainz.URLResource> {
        try await lookup(MusicBrainz.URLResource.self, id: id, options: options)
    }
    public func collection(id: String, options: MusicBrainz.Options = .init()) async throws -> BrainzResponse<MusicBrainz.Collection> {
        try await lookup(MusicBrainz.Collection.self, id: id, options: options)
    }
}
