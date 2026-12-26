local Package = script.Parent.Parent.Parent
local parent = Package.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local useLocalization = require(parent.Localization).Hooks.useLocalization

local View = Foundation.View
local Empty = Foundation.Empty
local IconSize = Foundation.Enums.IconSize

local FFlagPlayerListLocalizeGameText = require(Package.Flags.FFlagPlayerListLocalizeGameText)
local useLegacyAndTransparencyAwarePanelStyle = require(Package.Hooks.useLegacyAndTransparencyAwarePanelStyle)

local function fn() end

local function ServiceUnavailableStateImpl(props)
	local legacyAndTransparencyAwarePanelStyle = useLegacyAndTransparencyAwarePanelStyle(props.useLegacyPanelStyling)
	local body, retry

	if FFlagPlayerListLocalizeGameText then
		local localization = useLocalization({
			body = "InGame.PlayerList.LeaderboardUnavailable",
			retry = "InGame.PlayerList.Retry",
		})
		body = localization.body
		retry = localization.retry
	else
		body = "Leaderboard unavailable. Please try again later."
		retry = "Retry"
	end

	return React.createElement(View, {
		tag = legacyAndTransparencyAwarePanelStyle.panelTag,
		LayoutOrder = props.layoutOrder,
		backgroundStyle = legacyAndTransparencyAwarePanelStyle.backgroundStyle,
	}, {
		Content = React.createElement(Empty, {
			icon = { name = "triangle-exclamation", size = IconSize.Large },
			text = body,
			button = {
				text = retry,
				onActivated = props.onRetry or fn,
			},
		}),
	})
end

return React.memo(ServiceUnavailableStateImpl)