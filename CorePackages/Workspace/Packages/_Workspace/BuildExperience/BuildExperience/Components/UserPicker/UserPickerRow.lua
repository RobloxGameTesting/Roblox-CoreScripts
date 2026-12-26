local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local useLocalization = require(parent.Localization).Hooks.useLocalization

local useUserProfileInfo = require(script.Parent.useUserProfileInfo)
local LocalizationStrings = require(BuildExperience.LocalizationStrings)

local Icon = Foundation.Icon
local List = Foundation.List
local View = Foundation.View

local useTokens = Foundation.Hooks.useTokens

local AccessoryType = Foundation.Enums.AccessoryType
local IconName = Foundation.Enums.IconName
local IconSize = Foundation.Enums.IconSize

local function UserPickerRow(props)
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

	local trailing
	if props.isSelected then
		trailing = React.createElement(Icon, {
			name = IconName.CheckLarge,
			size = IconSize.Medium,
			style = tokens.Color.Content.Emphasis,
		})
	end

	local element = React.createElement(List.Item, {
		leading = {
			type = AccessoryType.Avatar,
			userId = props.userId,
		},
		title = if userProfileInfo.displayName ~= "" then userProfileInfo.displayName else unknownUser,
		description = username,
		trailing = trailing,
	})

	local element2 = React.createElement("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
	}, {
		Item = element,
		Scrim = if props.isDisabled
			then React.createElement("Frame", {
				Size = UDim2.fromScale(1, 1),
				BackgroundColor3 = tokens.Color.Surface.Surface_100.Color3,
				BackgroundTransparency = 0.5,
				BorderSizePixel = 0,
				ZIndex = 2,
			})
			else nil,
	})

	return React.createElement(View, {
		LayoutOrder = props.layoutOrder,
		onActivated = props.onToggle,
		stateLayer = {},
		isDisabled = props.isDisabled,
		tag = "size-full-0 auto-y",
		testId = props.testId,
	}, { Item = element2 })
end

return UserPickerRow