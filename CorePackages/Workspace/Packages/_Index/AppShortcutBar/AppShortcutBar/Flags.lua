local AppShortcutBar = script:FindFirstAncestor("AppShortcutBar")
local parent = AppShortcutBar.Parent

local AppUserLayers = require(parent.ExperimentLayers).AppUserLayers

return {
	FFlagEnableStickyShortcutBarOnAllPlatformsIxpEnabled = game:DefineFastFlag(
		"EnableStickyShortcutBarOnAllPlatformsIxpEnabled",
		false
	),
	FStringEnableStickyShortcutBarOnAllPlatformsIxpLayer = game:DefineFastString(
		"EnableStickyShortcutBarOnAllPlatformsIxpLayer",
		AppUserLayers.UnifyShortcutBarExposureLayer
	),
	FFlagStickyShortcutBarTvRemoteWithGamepad = game:DefineFastFlag("StickyShortcutBarTvRemoteWithGamepad", false),
	FFlagShortcutBarPlatformGamepadIcons = game:DefineFastFlag("ShortcutBarPlatformGamepadIcons", false),
	FFlagUnifyShortcutBarExposureTelemetry = game:DefineFastFlag("UnifyShortcutBarExposureTelemetry", false),
}