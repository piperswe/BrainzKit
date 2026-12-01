#!/usr/bin/env python3
"""Generate Codable value types from curated wire-field tables. No network or dependencies.

Every field is optional unless its type ends in !. A | separates the Swift name
from a wire key; absent |, camelCase is converted to the service's wire convention.
"""
from pathlib import Path
import re

ROOT = Path(__file__).resolve().parents[1]

MUSIC = {
    'LifeSpan': 'begin:PartialDate end:PartialDate ended:Bool',
    'Alias': 'name:String! sortName:String type:String typeId:String locale:String primary:Bool begin:PartialDate end:PartialDate ended:Bool',
    'Tag': 'name:String! count:Int',
    'Rating': 'value:Double votesCount:Int',
    'UserRating': 'value:Double',
    'Area': 'id:String! name:String sortName:String type:String typeId:String disambiguation:String iso31661Codes|iso-3166-1-codes:[String] iso31662Codes|iso-3166-2-codes:[String] iso31663Codes|iso-3166-3-codes:[String] lifeSpan:LifeSpan aliases:[Alias] relations:[Relation] annotation:String tags:[Tag] genres:[Genre] userTags:[Tag] userGenres:[Genre]',
    'Artist': 'id:String! name:String sortName:String disambiguation:String type:String typeId:String gender:String genderId:String country:String area:Area beginArea:Area endArea:Area lifeSpan:LifeSpan isnis:[String] ipis:[String] aliases:[Alias] annotation:String relations:[Relation] recordings:[Recording] releases:[Release] releaseGroups:[ReleaseGroup] works:[Work] tags:[Tag] genres:[Genre] userTags:[Tag] userGenres:[Genre] rating:Rating userRating:UserRating score:Int',
    'ArtistCredit': 'name:String joinphrase:String artist:Artist',
    'Event': 'id:String! name:String disambiguation:String type:String typeId:String lifeSpan:LifeSpan time:String cancelled:Bool setlist:String aliases:[Alias] relations:[Relation] annotation:String tags:[Tag] genres:[Genre] userTags:[Tag] userGenres:[Genre] rating:Rating userRating:UserRating score:Int',
    'Genre': 'id:String! name:String disambiguation:String count:Int',
    'Instrument': 'id:String! name:String disambiguation:String type:String typeId:String description:String aliases:[Alias] annotation:String relations:[Relation] tags:[Tag] genres:[Genre] userTags:[Tag] userGenres:[Genre] score:Int',
    'Label': 'id:String! name:String sortName:String disambiguation:String type:String typeId:String labelCode:Int country:String area:Area lifeSpan:LifeSpan isnis:[String] ipis:[String] releases:[Release] aliases:[Alias] annotation:String relations:[Relation] tags:[Tag] genres:[Genre] userTags:[Tag] userGenres:[Genre] rating:Rating userRating:UserRating score:Int',
    'Coordinates': 'latitude:String longitude:String',
    'Place': 'id:String! name:String disambiguation:String type:String typeId:String address:String area:Area coordinates:Coordinates lifeSpan:LifeSpan aliases:[Alias] annotation:String relations:[Relation] tags:[Tag] genres:[Genre] userTags:[Tag] userGenres:[Genre] score:Int',
    'Recording': 'id:String! title:String disambiguation:String length:Int video:Bool firstReleaseDate:PartialDate artistCredit:[ArtistCredit] isrcs:[String] releases:[Release] releaseGroups:[ReleaseGroup] aliases:[Alias] annotation:String relations:[Relation] tags:[Tag] genres:[Genre] userTags:[Tag] userGenres:[Genre] rating:Rating userRating:UserRating score:Int',
    'ReleaseGroup': 'id:String! title:String disambiguation:String firstReleaseDate:PartialDate primaryType:String primaryTypeId:String secondaryTypes:[String] secondaryTypeIds:[String] artistCredit:[ArtistCredit] releases:[Release] aliases:[Alias] annotation:String relations:[Relation] tags:[Tag] genres:[Genre] userTags:[Tag] userGenres:[Genre] rating:Rating userRating:UserRating score:Int',
    'TextRepresentation': 'language:String script:String',
    'ReleaseEvent': 'date:PartialDate area:Area',
    'CoverArtArchive': 'artwork:Bool count:Int front:Bool back:Bool darkened:Bool',
    'LabelInfo': 'catalogNumber:String label:Label',
    'Release': 'id:String! title:String disambiguation:String status:String statusId:String quality:String date:PartialDate country:String barcode:String asin:String packaging:String packagingId:String textRepresentation:TextRepresentation releaseEvents:[ReleaseEvent] coverArtArchive:CoverArtArchive artistCredit:[ArtistCredit] releaseGroup:ReleaseGroup labelInfo:[LabelInfo] media:[Medium] collections:[Collection] aliases:[Alias] annotation:String relations:[Relation] tags:[Tag] genres:[Genre] userTags:[Tag] userGenres:[Genre] score:Int',
    'Medium': 'position:Int title:String format:String formatId:String trackCount:Int trackOffset:Int discs:[Disc] tracks:[Track] pregap:Track dataTracks:[Track]',
    'Track': 'id:String! number:String position:Int title:String length:Int recording:Recording artistCredit:[ArtistCredit]',
    'Disc': 'id:String! sectors:Int offsets:[Int] offsetCount:Int releases:[Release]',
    'Series': 'id:String! name:String disambiguation:String type:String typeId:String orderingType:String orderingTypeId:String aliases:[Alias] annotation:String relations:[Relation] tags:[Tag] genres:[Genre] userTags:[Tag] userGenres:[Genre] score:Int',
    'WorkAttribute': 'type:String typeId:String value:String',
    'Work': 'id:String! title:String disambiguation:String type:String typeId:String language:String languages:[String] iswcs:[String] attributes:[WorkAttribute] aliases:[Alias] annotation:String relations:[Relation] tags:[Tag] genres:[Genre] userTags:[Tag] userGenres:[Genre] rating:Rating userRating:UserRating score:Int',
    'URLResource': 'id:String! resource:String relations:[Relation]',
    'Relation': 'type:String typeId:String targetType:String direction:String begin:PartialDate end:PartialDate ended:Bool attributes:[String] attributeIds:[String:String] attributeValues:[String:String] attributeCredits:[String:String] sourceCredit:String targetCredit:String target:String orderingKey:Int area:Area artist:Artist event:Event genre:Genre instrument:Instrument label:Label place:Place recording:Recording release:Release releaseGroup:ReleaseGroup series:Series work:Work url:URLResource',
    'Collection': 'id:String! name:String editor:String type:String typeId:String entityType:String areaCount:Int artistCount:Int eventCount:Int genreCount:Int instrumentCount:Int labelCount:Int placeCount:Int recordingCount:Int releaseCount:Int releaseGroupCount:Int seriesCount:Int workCount:Int areas:[Area] artists:[Artist] events:[Event] genres:[Genre] instruments:[Instrument] labels:[Label] places:[Place] recordings:[Recording] releases:[Release] releaseGroups:[ReleaseGroup] series:[Series] works:[Work]',
    'ISRCResult': 'isrc:String recordings:[Recording]',
    'ISWCResult': 'iswc:String works:[Work]',
    'URLResults': 'urls:[URLResource]',
    'UserTags': 'userTags:[Tag]',
    'UserRatings': 'userRating:UserRating',
    'Annotation': 'entity:String name:String text:String type:String score:Int',
    'CDStubTrack': 'title:String artist:String length:Int',
    'CDStub': 'id:String title:String artist:String barcode:String comment:String disambiguation:String trackCount:Int tracks:[CDStubTrack] score:Int count:Int',
}

CRITIQUE = {
    'License': 'id:String! fullName:String infoUrl:String',
    'User': 'id:String! displayName:String created:HTTPDate karma:Int userType:String email:String musicbrainzUsername:String',
    'Votes': 'positive:Int negative:Int',
    'Review': 'id:String! entityId:String! entityType:EntityType! created:HTTPDate lastUpdated:HTTPDate edits:Int language:String license:License popularity:Double source:String sourceUrl:String text:String rating:Int user:User votes:Votes isDraft:Bool metadata:JSONValue',
    'AverageRating': 'rating:Double averageRating:Double count:Int ratingCount:Int',
    'ReviewPage': 'reviews:[Review]! count:Int! limit:Int offset:Int averageRating:AverageRating',
    'ReviewResponse': 'review:Review!',
    'BatchReviews': 'reviews:[String:Review]! reviewIdMapping:[String:String]',
    'Revision': 'id:Int! reviewId:String text:String rating:Int timestamp:HTTPDate votesNegative:Int votesPositive:Int',
    'RevisionResponse': 'revision:Revision!',
    'Revisions': 'revisions:[Revision]!',
    'Vote': 'vote:Bool votedAt:HTTPDate',
    'VoteResponse': 'vote:Vote',
    'Languages': 'languages:[String]!',
    'UserResponse': 'user:User!',
    'UserPage': 'users:[User]! count:Int limit:Int offset:Int',
    'Application': 'website:String userId:String name:String redirectUri:String clientId:String clientSecret:String desc:String',
    'Applications': 'applications:[Application]!',
    'Token': 'scopes:String client:Application refreshToken:String',
    'Tokens': 'tokens:[Token]!',
}

LISTEN = {
    'TrackMetadata': 'artistName:String! trackName:String! releaseName:String additionalInfo:[String:JSONValue] mbidMapping:MBIDMapping',
    'MBIDMapping': 'artistMbids:[String] recordingMbid:String releaseMbid:String releaseName:String artists:[MetadataArtist] caaId:Int64 caaReleaseMbid:String',
    'Listen': 'listenedAt:Int64 insertedAt:Int64 recordingMsid:String playingNow:Bool trackMetadata:TrackMetadata! userName:String',
    'ListensPayload': 'listens:[Listen]! count:Int latestListenTs:Int64 oldestListenTs:Int64 userId:String userName:String playingNow:Bool',
    'CountPayload': 'count:Int!',
    'SimilarUser': 'userName:String! similarity:Double!',
    'TokenValidation': 'code:Int message:String valid:Bool! userName:String',
    'UserSearch': 'users:[User]! count:Int',
    'User': 'userName:String! userId:Int similarity:Double',
    'Services': 'userName:String services:[String]!',
    'LatestImport': 'musicbrainzId:String latestImport:Int64!',
    'SubmissionResult': 'status:String recordingMsid:String',
    'Export': 'exportId:Int! type:String availableUntil:ISO8601Timestamp created:ISO8601Timestamp status:ExportStatus! progress:String filename:String startTime:Int64 endTime:Int64',
    'PlaylistDocument': 'playlist:Playlist!',
    'Playlist': 'identifier:String title:String creator:String annotation:String date:String image:String location:String info:String license:String attribution:[String] track:[PlaylistTrack] extension|extension:[String:JSONValue]',
    'PlaylistTrack': 'identifier:[String] title:String creator:String album:String duration:Int64 image:String location:[String] extension|extension:[String:JSONValue]',
    'PlaylistPage': 'playlists:[PlaylistDocument]! count:Int offset:Int playlistCount:Int totalPlaylistCount:Int',
    'PlaylistSearchResult': 'playlist:Playlist creator:String playlistMbid:String mbid:String title:String description:String identifier:String',
    'PlaylistImport': 'playlists:[ExternalPlaylist]!',
    'ExternalPlaylist': 'id:String name:String description:String externalUrls:[String:String] tracks:JSONValue images:[PlaylistImage]',
    'PlaylistImage': 'url:String width:Int height:Int',
    'Feedback': 'created:Int64 recordingMbid:String recordingMsid:String score:Int userId:Int userName:String trackMetadata:TrackMetadata',
    'FeedbackPage': 'feedback:[Feedback]! count:Int offset:Int totalCount:Int userName:String',
    'Pin': 'rowId:Int! blurbContent:String created:Int64 pinnedUntil:Int64 recordingMbid:String recordingMsid:String trackMetadata:TrackMetadata userName:String',
    'PinResponse': 'pinnedRecording:Pin userName:String',
    'PinPage': 'pinnedRecordings:[Pin]! count:Int offset:Int totalCount:Int userName:String',
    'RecommendationFeedback': 'created:FlexibleTimestamp recordingMbid:String rating:String',
    'RecommendationFeedbackPage': 'feedback:[RecommendationFeedback]! count:Int offset:Int totalCount:Int userName:String',
    'Recommendation': 'recordingMbid:String! score:Double',
    'RecommendationPayload': 'lastUpdated:Int64 type:String entity:String mbids:[Recommendation]! userName:String count:Int totalMbidCount:Int offset:Int',
    'Popularity': 'recordingMbid:String artistMbid:String releaseMbid:String releaseGroupMbid:String totalListenCount:Int64 totalUserCount:Int64',
    'PopularRecording': 'artistMbids:[String] artistName:String caaId:Int64 caaReleaseMbid:String length:Int recordingMbid:String recordingName:String releaseColor:RGBColor releaseMbid:String releaseName:String totalListenCount:Int64 totalUserCount:Int64',
    'RGBColor': 'red:Int green:Int blue:Int',
    'RadioRecording': 'recordingMbid:String recordingName:String artistMbids:[String] artistName:String similarArtistMbid:String similarArtistName:String totalListenCount:Int64 percent:Double',
    'RadioPayload': 'jspf:PlaylistDocument feedback:[RadioFeedback]',
    'RadioFeedback': 'type:String message:String',
    'Tag': 'artistMbid:String count:Int genreMbid:String tag:String',
    'MetadataArtist': 'area:String artistMbid:String beginYear:Int endYear:Int mbid:String name:String artistCreditName:String type:String rels:[String:String] tag:MetadataTags joinPhrase:String releaseGroup:MetadataRelease recording:MetadataRecording',
    'MetadataArtistCredit': 'artistCreditId:Int name:String artists:[MetadataArtist]',
    'MetadataRelease': 'caaId:Int64 caaReleaseMbid:String date:PartialDate mbid:String name:String rels:[JSONValue] type:String',
    'MetadataRecording': 'length:Int mbid:String name:String rels:[JSONValue]',
    'MetadataTags': 'recording:[Tag] artist:[Tag] releaseGroup:[Tag]',
    'Metadata': 'artist:MetadataArtistCredit release:MetadataRelease releaseGroup:MetadataRelease recording:MetadataRecording tag:MetadataTags releaseColor:RGBColor releaseGroupMbid:String totalListenCount:Int64 totalUserCount:Int64',
    'LookupResult': 'artistCreditName:String artistMbids:[String] recordingMbid:String recordingName:String releaseMbid:String releaseName:String metadata:Metadata artistNameArg:String recordingNameArg:String releaseNameArg:String index:Int matchType:String',
    'ManualMappingResponse': 'status:String mapping:ManualMapping',
    'ManualMapping': 'recordingMsid:String recordingMbid:String userName:String',
    'FreshRelease': 'artistCreditName:String artistMbids:[String] caaId:Int64 caaReleaseMbid:String confidence:Double releaseDate:PartialDate releaseGroupMbid:String releaseGroupPrimaryType:String releaseGroupSecondaryType:String releaseMbid:String releaseName:String releaseTags:[Tag]',
    'FreshReleases': 'releases:[FreshRelease]! userName:String totalCount:Int',
    'ColorRelease': 'artistName:String color:[Int] dist:Double releaseMbid:String caaId:Int64 releaseName:String recordings:[TrackMetadata]',
    'ColorPayload': 'releases:[ColorRelease]!',
    'Flair': 'color:String emoji:String',
    'Donor': 'userName:String name:String amount:Double donation:Double currency:String donatedAt:ISO8601Timestamp musicbrainzId:String showFlair:Bool isListenbrainzUser:Bool flair:Flair',
    'Donors': 'donors:[Donor]!',
    'DumpInfo': 'id:Int! timestamp:String!',
    'StatusAge': 'age:Double name:String',
    'ServiceStatus': 'dumpAge:Double incomingListenCount:Int64 stats:[StatusAge] statsAge:Double time:Int64',
    'PlaylistStatus': 'playlists:[StatusAge] time:Int64',
    'StatsArtist': 'artistMbid:String artistName:String listenCount:Int64 artists:[MetadataArtist] artistMbids:[String]',
    'StatsRelease': 'artistMbids:[String] artistName:String listenCount:Int64 releaseMbid:String releaseName:String caaId:Int64 caaReleaseMbid:String',
    'StatsReleaseGroup': 'artistMbids:[String] artists:[MetadataArtist] artistName:String listenCount:Int64 releaseGroupMbid:String releaseGroupName:String caaId:Int64 caaReleaseMbid:String',
    'StatsRecording': 'artistMbids:[String] artists:[MetadataArtist] artistName:String listenCount:Int64 recordingMbid:String releaseMbid:String releaseName:String trackName:String recordingName:String caaId:Int64 caaReleaseMbid:String',
    'ListeningActivity': 'fromTs:Int64 toTs:Int64 timeRange:String listenCount:Int64',
    'ArtistActivity': 'name:String artistName:String artistMbid:String listenCount:Int64 albums:[AlbumActivity]',
    'AlbumActivity': 'name:String listenCount:Int64 releaseGroupMbid:String',
    'ArtistEvolution': 'timeUnit:String artistMbid:String artistName:String listenCount:Int64',
    'GenreActivity': 'genre:String hour:Int listenCount:Int64',
    'GenreActivityResponse': 'result:[GenreActivity]!',
    'EraActivity': 'decade:Int year:Int listenCount:Int64',
    'DailyActivity': 'day:Int hour:Int listenCount:Int64',
    'ArtistMap': 'country:String artistCount:Int listenCount:Int64 artists:[StatsArtist]',
    'Listener': 'userName:String listenCount:Int64',
    'StatisticsPayload': 'artists:[StatsArtist] releases:[StatsRelease] releaseGroups:[StatsReleaseGroup] recordings:[StatsRecording] listeningActivity:[ListeningActivity] artistActivity:[ArtistActivity] eraActivity:[EraActivity] artistEvolutionActivity:[ArtistEvolution] dailyActivity:[String:[DailyActivity]] artistMap:[ArtistMap] listeners:[Listener] count:Int offset:Int totalArtistCount:Int totalReleaseCount:Int totalReleaseGroupCount:Int totalRecordingCount:Int totalListenCount:Int64 totalUserCount:Int64 lastUpdated:Int64 range:StatisticsRange userId:String fromTs:Int64 toTs:Int64 artistMbid:String artistName:String artistMbids:[String] releaseGroupMbid:String releaseGroupName:String caaId:Int64 caaReleaseMbid:String',
    'YearInMusic': 'userName:String year:Int data:YearInMusicData',
    'YearInMusicData': 'artistEvolutionActivity:[ArtistEvolution] artistMap:[ArtistMap] dayOfWeek:String genreActivity:[GenreActivity] listensPerDay:[ListeningActivity] mostListenedYear:[String:Int] mostProminentColor:String newReleasesOfTopArtists:[YearRelease] totalListenCount:Int64 totalArtistsCount:Int totalRecordingsCount:Int totalListeningTime:Double totalNewArtistsDiscovered:Int totalReleaseGroupsCount:Int similarUsers:[String:Double] topGenres:[TopGenre] topArtists:[StatsArtist] topRecordings:[StatsRecording] topReleaseGroups:[StatsReleaseGroup] topReleases:[StatsRelease] topReleasesCoverart:[String:String] playlistDiscoveries|playlist-top-discoveries-for-year:JSONValue playlistMissed|playlist-top-missed-recordings-for-year:JSONValue playlistNew|playlist-top-new-recordings-for-year:JSONValue playlistTop|playlist-top-recordings-for-year:JSONValue playlistDiscoveriesCoverart|playlist-top-discoveries-for-year-coverart:[String:String] playlistMissedCoverart|playlist-top-missed-recordings-for-year-coverart:[String:String] playlistNewCoverart|playlist-top-new-recordings-for-year-coverart:[String:String] playlistTopCoverart|playlist-top-recordings-for-year-coverart:[String:String]',
    'TopGenre': 'genre:String genreCount:Int genreCountPercent:Double',
    'YearRelease': 'title:String type:String firstReleaseDate:PartialDate releaseMbid:String releaseGroupMbid:String caaId:Int64 caaReleaseMbid:String artistCreditNames:[String] artistCreditMbids:[String] artistCreditName:String artists:[MetadataArtist]',
    'Followers': 'followers:[String] following:[String] user:String userName:String',
    'Feed': 'events:[FeedEvent]! count:Int offset:Int userName:String userId:String',
    'FeedEvent': 'id:Int! eventType:String userName:String created:Double metadata:TimelineMetadata hidden:Bool',
    'TimelineMetadata': 'trackMetadata:TrackMetadata recordingMbid:String recordingMsid:String listenedAt:Int64 blurbContent:String message:String title:String url:String reviewId:String creator:String users:[String] lastUpdated:Int64',
    'FollowingListens': 'payload:FollowingListensPayload!',
    'FollowingListensPayload': 'listens:[Listen] userList:[String] count:Int',
}

def camel_to_wire(s, sep):
    return re.sub(r'(?<!^)(?=[A-Z])', sep, s).lower()

def emit(namespace, definitions, separator):
    out = ['// Generated by Scripts/generate_models.py; edit the curated field tables.', '@_exported import BrainzKitCore', 'import Foundation', '', f'extension {namespace} {{']
    for name, fields in definitions.items():
        specs=[]
        for item in fields.split():
            key, ty = item.split(':',1)
            if '|' in key: swift, wire = key.split('|',1)
            else: swift=key; wire=camel_to_wire(key,separator)
            if swift in ('type','extension','operator','protocol'): swift='`'+swift+'`'
            required=ty.endswith('!'); ty=ty.rstrip('!') + ('' if required else '?')
            specs.append((swift,wire,ty,required))
        out += [f'    public struct {name}: Codable, Sendable, Equatable {{']
        out += [f'        public var {s}: {t}' for s,w,t,r in specs]
        out += ['        public init(' + ', '.join(f'{s}: {t}'+('' if r else ' = nil') for s,w,t,r in specs) + ') {']
        out += [f'            self.{s} = {s}' for s,w,t,r in specs]
        out += ['        }','        enum CodingKeys: String, CodingKey {']
        out += [f'            case {s} = "{w}"' for s,w,t,r in specs]
        out += ['        }','    }','']
    out += ['}']
    (ROOT/f'Sources/{namespace}Kit/Models.swift').write_text('\n'.join(out)+'\n')

if __name__=='__main__':
    emit('MusicBrainz', MUSIC, '-')
    emit('CritiqueBrainz', CRITIQUE, '_')
    emit('ListenBrainz', LISTEN, '_')
