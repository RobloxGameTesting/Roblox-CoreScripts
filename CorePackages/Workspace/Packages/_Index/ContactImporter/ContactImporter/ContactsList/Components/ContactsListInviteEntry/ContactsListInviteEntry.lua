local ContactImporter = script:FindFirstAncestor("ContactImporter")
local dependencies = require(ContactImporter.dependencies)

local Roact = dependencies.Roact
local UIBlox = dependencies.UIBlox

local React = dependencies.React

local Button = UIBlox.App.Button.Button
local ButtonType = UIBlox.App.Button.Enum.ButtonType
local StyledTextLabel = UIBlox.App.Text.StyledTextLabel
local TextKeys = require(ContactImporter.Common.TextKeys)
local StandardButtonSize = UIBlox.App.Button.Enum.StandardButtonSize

local SMSProtocol = dependencies.SMSProtocol
local Dash = dependencies.Dash
local useStyle = dependencies.useStyle
local useLocalization = dependencies.useLocalization

local getFFlagContactsListEntryUpdatedTruncationFix = require(ContactImporter.Flags.getFFlagContactsListEntryUpdatedTruncationFix)

local sendInviteLink = require(script.Parent.sendInviteLink)

local v = { smsProtocol = SMSProtocol.default }

function ContactsListInviteEntry(entry)
	local joined = Dash.join(v, entry)

	local localization = useLocalization({ invite = TextKeys.INVITE_BUTTON_TEXT })
	local style = useStyle()
	local result = sendInviteLink({
		address = joined.phoneNumber,
		deviceContactId = joined.deviceContactId,
		smsProtocol = SMSProtocol.default,
	})

	local state, setState = React.useState(0)

	return Roact.createElement("Frame", {
		Name = joined.deviceContactId,
		Size = UDim2.new(1, 0, 0, 72),
		BorderSizePixel = 0,
		BackgroundTransparency = 1,
	}, {
		entryContent = Roact.createElement("Frame", {
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
		}, {
			padding = Roact.createElement("UIPadding", {
				PaddingTop = UDim.new(0, 26),
				PaddingBottom = UDim.new(0, 26),
			}),

			contactNameLabel = if getFFlagContactsListEntryUpdatedTruncationFix()
				then Roact.createElement(StyledTextLabel, {
					size = UDim2.new(1, state, 0, 20),
					colorStyle = style.Theme.TextEmphasis,
					fontStyle = style.Font.Header2,
					lineHeight = 1,
					text = joined.contactName,
					fluidSizing = false,
					richText = false,
					textWrapped = false,
					textXAlignment = Enum.TextXAlignment.Left,
					textYAlignment = Enum.TextYAlignment.Bottom,
					textTruncate = Enum.TextTruncate.AtEnd,
				})
				else Roact.createElement(StyledTextLabel, {
					automaticSize = Enum.AutomaticSize.Y,
					colorStyle = style.Theme.TextEmphasis,
					fontStyle = style.Font.Header2,
					lineHeight = 1,
					text = joined.contactName,
					textXAlignment = Enum.TextXAlignment.Left,
					textYAlignment = Enum.TextYAlignment.Bottom,
				}),

			sendInviteButton = if not joined.hasSentRequest
				then Roact.createElement(Button, {
					buttonType = ButtonType.PrimarySystem,
					position = UDim2.new(1, -1, 0.5, 0),
					anchorPoint = Vector2.new(1, 0.5),
					standardSize = StandardButtonSize.XSmall,
					fitContent = true,
					text = localization.invite,
					isDisabled = result.isLoading,
					onActivated = result.sendInvite,
					[React.Change.AbsoluteSize] = function(guiObject)
						if getFFlagContactsListEntryUpdatedTruncationFix() then
							setState(0 - (guiObject.AbsoluteSize.X + 10))
						end
					end,
				})
				else Roact.createElement(Button, {
					buttonType = ButtonType.Secondary,
					position = UDim2.new(1, -1, 0.5, 0),
					anchorPoint = Vector2.new(1, 0.5),
					standardSize = StandardButtonSize.XSmall,
					isDisabled = true,
					text = localization.invite,
					onActivated = Dash.noop,
					[React.Change.AbsoluteSize] = function(guiObject)
						if getFFlagContactsListEntryUpdatedTruncationFix() then
							setState(0 - (guiObject.AbsoluteSize.X + 10))
						end
					end,
				}),
		}),

		divider = if joined.hasDivider
			then Roact.createElement("Frame", {
				Size = UDim2.new(1, 0, 0, 1),
				Position = UDim2.new(0, 0, 1, 0),
				BorderSizePixel = 0,
				BackgroundColor3 = style.Theme.Divider.Color,
				BackgroundTransparency = style.Theme.Divider.Transparency,
			})
			else nil,
	})
end

return ContactsListInviteEntry