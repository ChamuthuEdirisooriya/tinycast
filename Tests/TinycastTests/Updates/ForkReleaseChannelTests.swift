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
}
