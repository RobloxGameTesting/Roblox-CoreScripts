local ShareSheet = script:FindFirstAncestor("ShareSheet")
local parent = ShareSheet.Parent

local Foundation = require(parent.Foundation)
local FriendsCommon = require(parent.FriendsCommon)
local React = require(parent.React)
local SocialCommon = require(parent.SocialCommon)

local PeoplePickerListView = require(script.Parent.PeoplePickerListView)

local Icon = Foundation.Icon
local IconName = Foundation.Enums.IconName
local IconSize = Foundation.Enums.IconSize
local useTokens = Foundation.Hooks.useTokens
local useGetPresenceByUserId = FriendsCommon.Hooks.useGetPresenceByUserId
local convertToFoundationPresenceEnum = SocialCommon.Utils.convertToFoundationPresenceEnum

local function usePeoplePickerListItemViewModel(data)
	local tokens = useTokens()

	local primaryUserId = if data.primaryUserId ~= "" and data.secondUserId == nil then data.primaryUserId else nil
	local getPresenceByUserId = useGetPresenceByUserId(primaryUserId)
	local userPresence
	if getPresenceByUserId and getPresenceByUserId.userPresenceType then
		userPresence = convertToFoundationPresenceEnum(getPresenceByUserId.userPresenceType)
	else
		userPresence = Foundation.Enums.UserPresence.None
	end

	local isLoading = data.isLoading == true

	local testId = data.testId or "people-picker-list-item"
	local isSelected = data.isSelected

	local trailing = React.useMemo(function()
		if not isSelected then
			return nil
		end

		return React.createElement(Icon, {
			name = IconName.Check,
			size = IconSize.Large,
			style = tokens.Color.Content.Emphasis,
			testId = `{testId}--selected-check`,
		})
	end, { isSelected, testId, tokens })

	return {
		leading = {
			type = "Avatar",
			userId = data.primaryUserId,
			secondUserId = data.secondUserId,
			userPresence = userPresence,
		},
		trailing = trailing,
		title = data.title,
		description = data.description,
		isLoading = isLoading,
		onActivated = data.onActivated,
		testId = testId,
	}
end

return usePeoplePickerListItemViewModel