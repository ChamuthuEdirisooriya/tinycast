import Foundation
import Testing

@testable import Tinycast

struct ForkReleaseChannelTests {
    @Test func theForkBundleUpdatesFromTheForksOwnStableReleases() {
        let fork = ReleaseChannel(bundleID: "com.tinycast.app.plus")
        #expect(fork == .fork)
        #expect(fork.updatesItself)
        #expect(fork.accepts(prerelease: false))
        #expect(!fork.accepts(prerelease: true))
        #expect(fork.releasesRepository == "ChamuthuEdirisooriya/tinycast")
    }

    @Test(arguments: [ReleaseChannel.stable, .beta, .development])
    func upstreamsChannelsReadUpstreamsReleases(_ channel: ReleaseChannel) {
        #expect(channel.releasesRepository == ReleaseFeed.repository)
    }

    /// Mirrors what fork.yml publishes: a tag without the `v`, and this exact archive name.
    @Test func theFeedFindsAReleaseTheForkPublishes() throws {
        let feed = Data(
            """
            [{"tag_name": "9.8.7", "prerelease": false, "draft": false,
              "html_url": "https://github.com/ChamuthuEdirisooriya/tinycast/releases/tag/9.8.7",
              "body": "", "published_at": "2026-12-15T18:00:00Z",
              "assets": [{"name": "Tinycast-9.8.7.zip", "size": 1024,
                "browser_download_url": "https://github.com/ChamuthuEdirisooriya/tinycast/releases/download/9.8.7/Tinycast-9.8.7.zip"}]}]
            """.utf8)
        let release = try #require(ReleaseFeed.newest(from: feed, channel: .fork))
        #expect(release.tag == "9.8.7")
    }
}
