local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local ChatAttachmentTileStatus = require(script.Parent.ChatAttachmentTileStatus)
local chatTypes = require(BuildExperience.Chat.chatTypes)

local FFlagBuildChatAttachmentTileShiftBackground = require(BuildExperience.Flags.FFlagBuildChatAttachmentTileShiftBackground)

local FoundationProvider = Foundation.FoundationProvider
local Icon = Foundation.Icon
local IconButton = Foundation.IconButton
local Progress = Foundation.Progress
local View = Foundation.View

local ButtonVariant = Foundation.Enums.ButtonVariant
local ColorMode = Foundation.Enums.ColorMode
local IconName = Foundation.Enums.IconName
local IconSize = Foundation.Enums.IconSize
local InputSize = Foundation.Enums.InputSize
local ProgressShape = Foundation.Enums.ProgressShape
local ProgressSize = Foundation.Enums.ProgressSize
local usePreferences = Foundation.Hooks.usePreferences
local useTokens = Foundation.Hooks.useTokens

local function ColorModeScope(props)
	local preferences = usePreferences()

	return React.createElement(View, {
		Size = UDim2.fromScale(1, 1),
		ZIndex = props.ZIndex,
	}, {
		Provider = React.createElement(FoundationProvider, {
			colorMode = props.colorMode,

			preferences = {
				preferredTextSize = preferences.preferredTextSize,
				preferredTransparency = preferences.preferredTransparency,
				reducedMotion = preferences.reducedMotion,
			},
		}, props.children),
	})
end

local function PendingOverlay(props)
	local tokens = useTokens()
	local groupTransparency = React.useBinding(0)
	local isError = props.status == ChatAttachmentTileStatus.Error

	return React.createElement(View, {
		backgroundStyle = tokens.Color.Common.Scrim,
		onActivated = if isError then props.onRetry else nil,
		tag = "size-full radius-medium",
		ZIndex = 2,
		testId = `{props.testId}.Scrim`,
	}, {
		DarkMode = React.createElement(ColorModeScope, { colorMode = ColorMode.Dark }, {
			Status = React.createElement(View, {
				tag = "position-center-center anchor-center-center auto-xy",
				testId = `{props.testId}.Status`,
			}, {
				Indicator = if isError
					then React.createElement(Icon, {
						name = IconName.TriangleExclamation,
						size = IconSize.Small,
						testId = `{props.testId}.ErrorIcon`,
					})
					else React.createElement(View, {
						GroupTransparency = groupTransparency,
						tag = "auto-xy clip",
					}, {
						Progress = React.createElement(Progress, {
							shape = ProgressShape.Circle,
							size = ProgressSize.Small,
							testId = `{props.testId}.Progress`,
						}),
					}),
			}),
		}),
	})
end

local function ChatAttachmentTile(props)
	local tokens = useTokens()
	if not (props.aspectRatio > 0 and props.aspectRatio < math.huge) then
		error(`ChatAttachmentTile needs a positive, finite aspectRatio, got {props.aspectRatio}`)
	end
	local testId = props.testId or "ChatAttachmentTile"
	local tile = props.tile
	local status = tile.status or ChatAttachmentTileStatus.Ready
	local isReady = status == ChatAttachmentTileStatus.Ready
	local size_2000 = tokens.Size.Size_2000
	local xSmall = tokens.Padding.XSmall
	local isMedia = props.isMedia or not isReady
	local remove
	if tile.onRemove ~= nil then
		remove = React.createElement(IconButton, {
			AnchorPoint = Vector2.new(1, 0),
			icon = IconName.X,
			isCircular = true,
			onActivated = tile.onRemove,
			Position = UDim2.new(1, -xSmall, 0, xSmall),
			size = InputSize.XSmall,
			variant = if isMedia then ButtonVariant.OverMedia else ButtonVariant.Utility,
			ZIndex = 4,
			testId = `{testId}.Remove`,
		})
	end

	return React.createElement(View, {
		LayoutOrder = tile.LayoutOrder,

		Size = UDim2.fromOffset(math.round(size_2000 * props.aspectRatio / 2) * 2, size_2000),
		tag = {
			["radius-medium clip"] = true,
			["bg-shift-100"] = FFlagBuildChatAttachmentTileShiftBackground,
			["bg-surface-100"] = not FFlagBuildChatAttachmentTileShiftBackground,
		},
		testId = testId,
	}, {
		Content = React.createElement(React.Fragment, nil, props.children),
		Pending = if isReady
			then nil
			else React.createElement(PendingOverlay, { status = status, onRetry = tile.onRetry, testId = testId }),

		Press = if isReady and tile.onActivated ~= nil
			then React.createElement(View, {
				onActivated = tile.onActivated,
				tag = "size-full radius-medium",
				ZIndex = 3,
				testId = `{testId}.Press`,
			})
			else nil,

		Remove = if isMedia and remove ~= nil
			then React.createElement(
				ColorModeScope,
				{ colorMode = ColorMode.Light, ZIndex = 4 },
				{ Remove = remove }
			)
			else remove,
	})
end

return ChatAttachmentTile