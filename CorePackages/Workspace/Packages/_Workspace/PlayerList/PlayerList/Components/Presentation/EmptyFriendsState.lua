local Package = script.Parent.Parent.Parent
local parent = Package.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local useLocalization = require(parent.Localization).Hooks.useLocalization

local View = Foundation.View
local Text = Foundation.Text

local FFlagPlayerListLocalizeGameText = require(Package.Flags.FFlagPlayerListLocalizeGameText)
local useLegacyAndTransparencyAwarePanelStyle = require(Package.Hooks.useLegacyAndTransparencyAwarePanelStyle)

local function EmptyFriendsStateImpl(props)
	local legacyAndTransparencyAwarePanelStyle = useLegacyAndTransparencyAwarePanelStyle(props.useLegacyPanelStyling)

	local friendsEmpty
	if FFlagPlayerListLocalizeGameText then
		friendsEmpty = useLocalization({ friendsEmpty = "InGame.PlayerList.FriendsEmpty" }).friendsEmpty
	else
		friendsEmpty = "None of your friends have played this experience yet."
	end

	return React.createElement(View, {
		tag = legacyAndTransparencyAwarePanelStyle.panelTag,
		LayoutOrder = props.layoutOrder,
		backgroundStyle = legacyAndTransparencyAwarePanelStyle.backgroundStyle,
	}, {
		Message = React.createElement(Text, {
			Text = friendsEmpty,
			tag = "size-full-0 auto-y text-body-small text-align-x-center content-default",
			TextWrapped = true,
		}),
	})
end

return React.memo(EmptyFriendsStateImpl)