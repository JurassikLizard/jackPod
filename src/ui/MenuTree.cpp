#include "MenuItem.h"

// Ground-zero tree from DESIGN.md. Edit this directly to add/rearrange
// menu items — no other code needs to change.
std::unique_ptr<MenuItem> buildMenuTree()
{
    auto root = std::make_unique<MenuItem>();
    root->name = QStringLiteral("Main Menu");

    auto spotify = root->addChild(QStringLiteral("Spotify"));
    spotify->actionId = QStringLiteral("action.spotify");
    spotify->addChild(QStringLiteral("Browse"), QStringLiteral("action.spotify.browse"));
    spotify->addChild(QStringLiteral("Playlists"), QStringLiteral("action.spotify.playlists"));
    spotify->addChild(QStringLiteral("Artists"), QStringLiteral("action.spotify.artists"));
    spotify->addChild(QStringLiteral("Podcasts"), QStringLiteral("action.spotify.podcasts"));

    auto settings = root->addChild(QStringLiteral("Settings"));
    settings->actionId = QStringLiteral("action.settings");
    auto abc = settings->addChild(QStringLiteral("ABC"));
    abc->actionId = QStringLiteral("action.settings.abc");
    abc->addChild(QStringLiteral("Date & Time"), QStringLiteral("action.settings.abc.dateandtime"));
    settings->addChild(QStringLiteral("Date & Time"), QStringLiteral("action.settings.datetime"));
    settings->addChild(QStringLiteral("Display"), QStringLiteral("action.settings.display"));
    settings->addChild(QStringLiteral("Sound"), QStringLiteral("action.settings.sound"));
    settings->addChild(QStringLiteral("Storage"), QStringLiteral("action.settings.storage"));

    root->addChild(QStringLiteral("Now Playing"), QStringLiteral("action.nowPlaying"));
    root->addChild(QStringLiteral("About"), QStringLiteral("action.about"));

    return root;
}