local FriendsLanding = script:FindFirstAncestor("FriendsLanding")
local parent = FriendsLanding.Parent
local useLocalization = require(parent.Localization).Hooks.useLocalization
local dependencyArray = require(parent.RoactUtils).Hooks.dependencyArray

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Chip = Foundation.Chip
local filterStates = require(FriendsLanding.Friends.filterStates)
local FriendsLandingContext = require(FriendsLanding.FriendsLandingContext)
local FFlagDisableFriendsLandingFilterChipsWithNoFriends = require(FriendsLanding.Flags.FFlagDisableFriendsLandingFilterChipsWithNoFriends)
local FFlagTrustedFriendStarEnabled = require(parent.SharedFlags).FFlagTrustedFriendStarEnabled

local list = {
	filterStates.All,
	filterStates.Online,
	filterStates.Trusted,
}

local byId = {
	[filterStates.All] = "all",
	[filterStates.Online] = "online",
	[filterStates.Trusted] = "trusted",
}

local list2 = { "allFriendsChip", "onlineFriendsChip", "trustedFriendsChip" }

function ChipFilterGroup(props)
	local context = React.useContext(FriendsLandingContext.Context)
	local filter = context.filter
	local localization = useLocalization({
		all = "Feature.Friends.Label.All",
		online = "Common.Presence.Label.Online",
		trusted = "Feature.Friends.TrustedConnection.Label.Trusted",
	})

	local children = React.useMemo(function()
		local children = {}
		for layoutOrder, id in ipairs(list) do
			children[list2[layoutOrder]] = React.createElement(Chip, {
				id = id,
				testId =
					if FFlagTrustedFriendStarEnabled then `--social-friends-landing-chip-filter-{byId[id]}` else nil,

				text = localization[byId[id]],

				leading = if FFlagTrustedFriendStarEnabled and id == filterStates.Trusted
					then Foundation.Enums.IconName.CircleStar
					else nil,

				LayoutOrder = layoutOrder,
				onActivated = function()
					props.onActivated(id)
				end,
				isChecked = filter == id,
				isDisabled = if FFlagDisableFriendsLandingFilterChipsWithNoFriends then props.isDisabled else nil,
			})
		end
		return children
	end, dependencyArray(
		localization,
		filter,
		props.onActivated,
		if FFlagDisableFriendsLandingFilterChipsWithNoFriends then props.isDisabled else nil
	))

	return React.createElement("Frame", {
		Size = UDim2.new(1, 0, 0, 32),
		LayoutOrder = props.layoutOrder,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
	}, {
		Layout = React.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 8),
		}),
		allFriendsChip = children.allFriendsChip,
		onlineFriendsChip = children.onlineFriendsChip,
		trustedFriendsChip = children.trustedFriendsChip,
	})
end

return ChipFilterGroup