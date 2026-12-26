local StreamNotifications = script:FindFirstAncestor("StreamNotifications")
local parent = StreamNotifications.Parent
local constants = require(StreamNotifications.constants)

local useLocalization = require(parent.Localization).Hooks.useLocalization

local React = require(parent.React)
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local UIBlox = require(parent.UIBlox)
local Foundation = require(parent.Foundation)
local useStyle = UIBlox.Core.Style.useStyle
local useTokens = Foundation.Hooks.useTokens
local normalizeFontFace = Foundation.Utility.normalizeFontFace
local IconButton = UIBlox.App.Button.IconButton
local IconSize = UIBlox.App.ImageSet.Enum.IconSize
local UserInputService = game:GetService("UserInputService")

local EventStream = require(StreamNotifications.analytics.analyticsService).EventStream
local NotificationHelper = require(parent.NotificationsCommon).NotificationHelper
local analyticsConstants = require(StreamNotifications.analytics.analyticsConstants)

local StreamNotificationDropdownExperimentation = require(StreamNotifications.StreamNotificationDropdownExperimentation)
local StreamNotificationSettingsExperimentation = require(StreamNotifications.StreamNotificationSettingsExperimentation)
local StreamNotificationSettingsActivation = require(StreamNotifications.StreamNotificationSettingsActivation)
local SharedFlags = require(parent.SharedFlags)
local FFlagStreamNotificationUXSettingsHeader = SharedFlags.FFlagStreamNotificationUXSettingsHeader
local FFlagLuaAppAddTestIdsForArrow = SharedFlags.FFlagLuaAppAddTestIdsForArrow

local function getSettingsButtonSize(height: number, padding: number): number -- 5 equivalent calls inferred from this helper
	return height - padding * 2
end

local function StreamNotificationsHeader(p)
	local style = useStyle()
	local tokens = useTokens()
	local fontFace = normalizeFontFace(tokens.Typography.HeadingSmall.Font)
	local fontSize = tokens.Typography.HeadingSmall.FontSize
	local y
	if UserInputService.StatusBarSize and p.isSmallScreen then
		y = UserInputService.StatusBarSize.Y
	else
		y = 0
	end

	local localization = useLocalization({ headerText = constants.Text.HeaderKey })

	local dropdownEnabled = StreamNotificationDropdownExperimentation.getDropdownEnabled()

	local settingsGearEnabled = false
	local function onActivated() end

	if FFlagStreamNotificationUXSettingsHeader then
		local dispatch = useDispatch()
		settingsGearEnabled = StreamNotificationSettingsExperimentation.getSettingsGearEnabled()
		onActivated = StreamNotificationSettingsActivation.createOnSettingsActivated(
			settingsGearEnabled,
			dropdownEnabled,
			p.displayStream,
			dispatch
		)
	end

	if dropdownEnabled then
		local headerMinHeight = constants.Dropdown.HeaderMinHeight
		local settingsButtonSize = getSettingsButtonSize(headerMinHeight, constants.DefaultPadding) -- inferred equivalent call
		local settingsButtonSize2 = if settingsGearEnabled then settingsButtonSize else 0
		return React.createElement("Frame", {
			Size = UDim2.new(1, 0, 0, headerMinHeight),
			BackgroundTransparency = 1,
			LayoutOrder = 1,
		}, {
			HeaderText = React.createElement("TextLabel", {
				Text = localization and localization.headerText,
				FontFace = fontFace,
				TextSize = fontSize,
				TextColor3 = style.Theme.TextEmphasis.Color,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Center,
				Size = UDim2.new(1, -settingsButtonSize2, 1, 0),
				BackgroundTransparency = 1,
				[React.Tag] = FFlagLuaAppAddTestIdsForArrow and "data-testid=--stream-notifications-header-title" or nil,
			}),
			SettingsButton = if FFlagStreamNotificationUXSettingsHeader and settingsGearEnabled
				then React.createElement(IconButton, {
					anchorPoint = Vector2.new(1, 0.5),
					iconSize = IconSize.Medium,
					icon = constants.Modal.SettingsIcon,
					position = UDim2.new(1, 0, 0.5, 0),
					size = UDim2.fromOffset(settingsButtonSize, settingsButtonSize),
					onActivated = onActivated,
				})
				else nil,
		})
	end

	return React.createElement("Frame", {
		Size = UDim2.new(1, 0, 0, constants.Modal.HeaderHeight + y),
		BackgroundTransparency = 1,
	}, {
		HeaderFrame = React.createElement("Frame", {
			Size = UDim2.new(1, 0, 0, constants.Modal.HeaderHeight),
			BackgroundTransparency = 1,
			Position = UDim2.new(0, 0, 1, 0),
			AnchorPoint = Vector2.new(0, 1),
		}, {
			CloseModal = React.createElement(IconButton, {
				anchorPoint = Vector2.new(0, 0),
				iconSize = IconSize.Medium,
				icon = if p.isSmallScreen then constants.Modal.BackIcon else constants.Modal.CloseIcon,
				layoutOrder = 1,
				size = UDim2.new(
					0,
					getSettingsButtonSize(constants.Modal.HeaderHeight, constants.Modal.Padding), -- inferred equivalent call
					0,
					getSettingsButtonSize(constants.Modal.HeaderHeight, constants.Modal.Padding) -- inferred equivalent call
				),
				position = UDim2.fromOffset(constants.Modal.Padding, constants.Modal.Padding),
				onActivated = function()
					p.displayStream(false)
					NotificationHelper.fireEvent(
						EventStream,
						analyticsConstants.Context.click,
						analyticsConstants.EventNames.closeContent,
						{ closeMethod = analyticsConstants.CloseMethod.closeIcon }
					)
				end,
			}),
			HeaderText = React.createElement("TextLabel", {
				Text = localization and localization.headerText,
				FontFace = fontFace,
				TextSize = fontSize,
				TextColor3 = style.Theme.TextEmphasis.Color,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(0.5, 0, 0.5, 0),
				Size = UDim2.new(1, 0, 0, constants.Modal.HeaderHeight),
				BackgroundTransparency = 1,
				[React.Tag] = FFlagLuaAppAddTestIdsForArrow and "data-testid=--stream-notifications-header-title" or nil,
			}),
			SettingsButton = if FFlagStreamNotificationUXSettingsHeader and settingsGearEnabled
				then React.createElement(IconButton, {
					anchorPoint = Vector2.new(1, 0),
					iconSize = IconSize.Medium,
					icon = constants.Modal.SettingsIcon,
					position = UDim2.new(1, -constants.Modal.Padding, 0, constants.Modal.Padding),
					size = UDim2.fromOffset(
						getSettingsButtonSize(constants.Modal.HeaderHeight, constants.Modal.Padding), -- inferred equivalent call
						getSettingsButtonSize(constants.Modal.HeaderHeight, constants.Modal.Padding) -- inferred equivalent call
					),
					onActivated = onActivated,
				})
				else nil,
		}),
	})
end

return StreamNotificationsHeader