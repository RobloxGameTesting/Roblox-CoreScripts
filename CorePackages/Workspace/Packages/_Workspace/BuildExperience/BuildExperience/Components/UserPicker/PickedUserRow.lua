local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local useLocalization = require(parent.Localization).Hooks.useLocalization

local useUserProfileInfo = require(script.Parent.useUserProfileInfo)
local LocalizationStrings = require(BuildExperience.LocalizationStrings)

local IconButton = Foundation.IconButton
local List = Foundation.List
local Loading = Foundation.Loading
local View = Foundation.View

local useTokens = Foundation.Hooks.useTokens

local IconName = Foundation.Enums.IconName
local IconSize = Foundation.Enums.IconSize
local AccessoryType = Foundation.Enums.AccessoryType

local function PickedUserRow(props)
	local userProfileInfo = useUserProfileInfo(props.userId)
	local localization = useLocalization({
		unknownUser = LocalizationStrings.PRIVATE_INVITES_UNKNOWN_USER,
		username = {
			LocalizationStrings.USER_PICKER_USERNAME,
			USERNAME = userProfileInfo.username,
		},
	})
	local unknownUser = localization.unknownUser
	local username = localization.username
	local tokens = useTokens()

	local size_1000 = tokens.Size.Size_1000

	local trailing = if props.isRemoving
		then React.createElement(View, {
			Size = UDim2.fromOffset(size_1000, size_1000),
			tag = "align-x-center align-y-center",
			testId = `{props.testId}-removing`,
		}, {
			Spinner = React.createElement(Loading, { size = IconSize.Small }),
		})
		else React.createElement(IconButton, {
			icon = IconName.TrashCan,
			onActivated = function()
				props.onRemove(props.userId)
			end,
			testId = `{props.testId}-remove`,
		})

	return React.createElement(List.Item, {
		LayoutOrder = props.LayoutOrder,
		leading = {
			type = AccessoryType.Avatar,
			userId = props.userId,
		},
		title = if userProfileInfo.displayName ~= "" then userProfileInfo.displayName else unknownUser,
		description = username,
		trailing = trailing,
		testId = props.testId,
	})
end

return PickedUserRow