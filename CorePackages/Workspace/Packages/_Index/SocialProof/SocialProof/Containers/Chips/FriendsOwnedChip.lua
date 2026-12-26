local SocialProof = script:FindFirstAncestor("SocialProof")
local parent = SocialProof.Parent

local Foundation = require(parent.Foundation)
local Chip = Foundation.Chip

local React = require(parent.React)
local RoactUtils = require(parent.RoactUtils)
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local NavigationRodux = require(parent.NavigationRodux)
local NavigateDown = NavigationRodux.Thunks.NavigateDown
local FFlagSignalsNavP3Dispatch = require(parent.SharedFlags).FFlagSignalsNavP3Dispatch

local navigationCommands =
	if FFlagSignalsNavP3Dispatch then require(parent.RobloxAppNavigation).NavigationCommands else nil

local AppPage = require(parent.RobloxAppEnums).AppPage
local AvatarGroupType = Foundation.Enums.AvatarGroupType
local useEntityConnectionsPagination = require(SocialProof.Hooks.useEntityConnectionsPagination)
local Enums = require(SocialProof.Common.Enums)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local Types = require(SocialProof.Common.Types)

local SharedFlags = require(parent.SharedFlags)

local FFlagEnableSocialProofOnItemDetailsRoactGamepadNavigation = SharedFlags.FFlagEnableSocialProofOnItemDetailsRoactGamepadNavigation

local function FriendsOwnedChip(props, ref)
	local fromProfile = props.fromProfile
	local itemId = props.itemId
	local itemType = props.itemType

	local dispatch = useDispatch()

	local entityConnectionsPagination = useEntityConnectionsPagination({
		entityId = itemId,
		entityType = itemType,
		connectionType = Enums.ConnectionType.Friend,
	})

	local userIds = entityConnectionsPagination.userIds or {}

	local avatars = { table.unpack(userIds, 1, math.min(2, #userIds)) }
	local totalConnections = entityConnectionsPagination.totalConnections or 0

	local onActivated = React.useCallback(function()
		local v = {
			name = AppPage.FriendsOwnedUserList,
			extraProps = {
				entityId = itemId,
				entityType = itemType,
				source = fromProfile and "profile" or "marketplace",
			},
		}
		if FFlagSignalsNavP3Dispatch then
			navigationCommands.down(navigationCommands.fromLegacyPage(v))
		else
			dispatch(NavigateDown(v))
		end
	end, { dispatch, itemId, itemType, fromProfile })

	local localization = useLocalization({
		connectionsOwn = {
			"Feature.Friends.Label.FriendsOwn",
			numberOfConnections = totalConnections,
		},
		singleConnectionOwns = "Feature.Friends.Label.FriendOwns",
	})

	local text = if totalConnections == 1 then localization.singleConnectionOwns else localization.connectionsOwn

	if FFlagEnableSocialProofOnItemDetailsRoactGamepadNavigation then
		React.useEffect(function()
			if totalConnections > 0 and props.chipIsRenderedCallback then
				props.chipIsRenderedCallback(true)
			end
		end, { totalConnections, props.chipIsRenderedCallback })
	end

	if totalConnections == 0 then
		return nil
	end

	return React.createElement(Chip, {
		LayoutOrder = props.layoutOrder or 0,
		text = text,
		onActivated = onActivated,
		leading = {
			type = "AvatarGroup",
			props = {
				avatars = avatars,
				type = AvatarGroupType.Stacked,
				max = 2,
			},
		},
		ref = ref,
		NextSelectionUp = props.NextSelectionUp,
		NextSelectionDown = props.NextSelectionDown,
		NextSelectionRight = props.NextSelectionRight,
		NextSelectionLeft = props.NextSelectionLeft,
	})
end

return React.forwardRef(FriendsOwnedChip)