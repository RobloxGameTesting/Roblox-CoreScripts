local AppStartup = script:FindFirstAncestor("AppStartup")
local parent = AppStartup.Parent
local Dash = require(parent.Dash)
local React = require(parent.React)
local UIBlox = require(parent.UIBlox)
local InteractiveAlert = UIBlox.App.Dialog.Alert.InteractiveAlert
local ButtonType = UIBlox.App.Button.Enum.ButtonType
local Images = UIBlox.App.ImageSet.Images
local LinkButton = UIBlox.App.Button.LinkButton

local startupMessageActionButtonEnabled = game:GetEngineFeature("StartupMessageActionButtonEnabled")

local function StartupMessage(props)
	local localizedStrings = props.localizedStrings
	local message = props.message
	local overlayColor = props.overlayColor
	local onDismissed = props.onDismissed
	local onActionButtonActivated = props.onActionButtonActivated
	local screenSize = props.screenSize

	local actionButtonText = if startupMessageActionButtonEnabled then localizedStrings.actionButtonText else nil

	local v
	if startupMessageActionButtonEnabled then
		local buttons = {}
		if actionButtonText then
			table.insert(buttons, {
				buttonType = ButtonType.PrimaryContextual,
				props = {
					onActivated = onActionButtonActivated,
					text = actionButtonText,
				},
			})
		end
		if not message.isBlocking then
			table.insert(buttons, {
				buttonType = if actionButtonText then ButtonType.Secondary else ButtonType.PrimarySystem,
				props = {
					onActivated = onDismissed,
					text = localizedStrings.buttonText,
				},
			})
		end

		v = if #buttons > 0 then { buttons = buttons } else nil
	end

	local mapped = Dash.map(props.localizedLinks, function(localizedLink)
		return React.createElement(LinkButton, {
			text = localizedLink.label,
			onActivated = function()
				props.onOpenUrl(localizedLink.url, localizedLink.label)
			end,
		})
	end)

	return React.createElement("Frame", {
		Size = UDim2.new(1, 0, 1, 0),
		Position = UDim2.new(0, 0, 0, 0),
		BackgroundTransparency = if message.isBlocking then 0 else overlayColor.Transparency,
		BackgroundColor3 = overlayColor.Color3,
		Active = true,
		ref = props.focusNavRef,
		SelectionGroup = true,
		SelectionBehaviorDown = Enum.SelectionBehavior.Stop,
		SelectionBehaviorUp = Enum.SelectionBehavior.Stop,
		SelectionBehaviorLeft = Enum.SelectionBehavior.Stop,
		SelectionBehaviorRight = Enum.SelectionBehavior.Stop,
	}, {
		InteractiveAlert = React.createElement(InteractiveAlert, {
			screenSize = screenSize,
			title = localizedStrings.titleText or "",
			bodyText = localizedStrings.bodyText or "",
			titleIcon = Images["icons/status/error_large"],
			middleContent = function()
				return React.createElement(
					"Frame",
					{
						Size = UDim2.fromScale(1, 0),
						AutomaticSize = Enum.AutomaticSize.Y,
						BorderSizePixel = 0,
						BackgroundTransparency = 1,
					},
					Dash.append({
						UIListLayout = React.createElement("UIListLayout", {
							SortOrder = Enum.SortOrder.LayoutOrder,
							FillDirection = Enum.FillDirection.Vertical,
							VerticalAlignment = Enum.VerticalAlignment.Top,
							HorizontalAlignment = Enum.HorizontalAlignment.Center,
						}),
					}, mapped)
				)
			end,
			buttonStackInfo = if startupMessageActionButtonEnabled then v
				elseif message.isBlocking then nil
				else {
					buttons = {
						{
							buttonType = ButtonType.PrimarySystem,
							props = {
								onActivated = onDismissed,
								text = localizedStrings.buttonText,
							},
						},
					},
				},
		}),
	})
end

return StartupMessage