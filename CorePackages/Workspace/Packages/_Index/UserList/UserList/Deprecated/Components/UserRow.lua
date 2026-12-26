local UserList = script:FindFirstAncestor("UserList")
local parent = UserList.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Radius = Foundation.Enums.Radius
local Skeleton = Foundation.Skeleton

local Avatar = Foundation.Avatar
local InputSize = Foundation.Enums.InputSize
local useTokens = Foundation.Hooks.useTokens

local function UserRow(props)
	local flag = props.displayName == "" or props.username == ""
	local displayName = props.displayName
	local text = `@{props.username}`
	local userId = tonumber(props.userId)

	local tokens = useTokens()

	if userId == nil then
		return nil
	end

	return React.createElement("TextButton", {
		Size = UDim2.new(1, 0, 0, 48),
		BackgroundTransparency = 1,
		Text = "",
		BorderSizePixel = 0,
		[React.Event.Activated] = props.onActivated,
	}, {
		Layout = React.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 12),
		}),

		Avatar = React.createElement(Avatar, {
			userId = userId,
			size = InputSize.Large,
			userPresence = props.userPresence,
			backgroundStyle = tokens.Color.Shift.Shift_300,
			LayoutOrder = 1,
		}),

		UserInfo = React.createElement(
			Foundation.View,
			{ tag = "size-full-0 auto-y col gap-xsmall align-x-left align-y-center", LayoutOrder = 2 },
			{
				DisplayName = if not flag
					then React.createElement(Foundation.Text, {
						LayoutOrder = 1,
						Text = displayName,
						tag = "auto-xy text-title-medium content-emphasis text-align-x-left",
					})
					else nil,

				Username = if not flag
					then React.createElement(Foundation.Text, {
						LayoutOrder = 2,
						Text = text,
						tag = "auto-xy text-body-medium content-default text-align-x-left",
					})
					else nil,

				ShimmerDisplayName = if flag
					then React.createElement(Skeleton, {
						LayoutOrder = 1,
						Size = UDim2.new(
							0.8,
							0,
							0,
							tokens.Typography.TitleMedium.FontSize + tokens.Typography.BodyMedium.FontSize
						),
						radius = Radius.Circle,
					})
					else nil,
			}
		),
	})
end

return UserRow