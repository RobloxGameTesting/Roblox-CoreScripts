local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)
local DataHydration = require(parent.DataHydration)
local Signals = require(parent.Signals)
local useSignalState = require(parent.SignalsReact).useSignalState
local UserProfiles = require(parent.UserProfiles)
local TextKeys = require(ProfilePlatform.Common.TextKeys)

local FFlagEnableBlackbirdCheck = require(parent.SharedFlags).FFlagEnableBlackbirdCheck

local useIsRobloxSubscriber = UserProfiles.Hooks.useIsRobloxSubscriber
local useLocalization = Localization.Hooks.useLocalization
local TrustedConnectionsStore = DataHydration.TrustedConnections.TrustedConnectionsStore

local View = Foundation.View
local Badge = Foundation.Badge
local BadgeVariant = Foundation.Enums.BadgeVariant
local BadgeSize = Foundation.Enums.BadgeSize
local BadgeShape = Foundation.Enums.BadgeShape
local IconVariant = Foundation.Enums.IconVariant
local IconPosition = Foundation.Enums.IconPosition
local IconName = Foundation.Enums.IconName

local list = {
	{ key = "trusted", icon = IconName.CircleStar, testIdSuffix = "trusted" },
	{ key = "verified", icon = IconName.VerifiedMono, testIdSuffix = "verified" },
	{ key = "robloxPlus", icon = IconName.RobloxPlus, testIdSuffix = "roblox-plus" },
	{ key = "robloxAdmin", icon = IconName.Tilt, testIdSuffix = "roblox-admin" },
}

local function AboutBadges(props)
	local localization = useLocalization({
		trusted = TextKeys.InsigniaTrusted,
		verified = TextKeys.InsigniaVerified,
		robloxPlus = TextKeys.InsigniaPlus,
		robloxAdmin = TextKeys.InsigniaRobloxAdmin,
	})

	local computed = React.useMemo(function()
		local trustedConnectionsStore = TrustedConnectionsStore.get()
		return Signals.createComputed(function(p)
			if props.userId ~= "" then
				return (trustedConnectionsStore.getIsTrustedConnection(props.userId).data(p))
			end
			return nil
		end)
	end, { props.userId })
	local signalState = useSignalState(computed)

	local isRobloxSubscriber = if FFlagEnableBlackbirdCheck then useIsRobloxSubscriber(props.userId) else nil

	local dict = {
		trusted = signalState == true,
		verified = props.isVerified == true,
		robloxPlus = isRobloxSubscriber == true,
		robloxAdmin = props.isRobloxAdmin == true,
	}

	local testId = props.testId or "--about-badges"
	local children = {}
	for layoutOrder, item in list do
		if dict[item.key] then
			children[item.key] = React.createElement(Badge, {
				LayoutOrder = layoutOrder,
				text = localization[item.key],
				icon = {
					name = item.icon,
					variant = IconVariant.Regular,
					position = IconPosition.Left,
				},
				variant = BadgeVariant.Standard,
				size = BadgeSize.Small,
				shape = BadgeShape.Pill,
				testId = `{testId}--{item.testIdSuffix}`,
			})
		end
	end
	if next(children) == nil then
		return nil
	end

	return React.createElement(View, {
		LayoutOrder = props.layoutOrder,
		tag = "row wrap gap-small size-full-0 auto-y",
		testId = testId,
	}, children)
end

return AboutBadges