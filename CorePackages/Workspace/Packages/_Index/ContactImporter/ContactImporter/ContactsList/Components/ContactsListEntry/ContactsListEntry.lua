local ContactImporter = script:FindFirstAncestor("ContactImporter")
local parent = ContactImporter.Parent
local dependencies = require(ContactImporter.dependencies)
local Constants = require(ContactImporter.Common.Constants)
local NavigationRodux = require(parent.NavigationRodux)
local AppPage = require(parent.RobloxAppEnums).AppPage

local Roact = dependencies.Roact
local UIBlox = dependencies.UIBlox
local RoactRodux = dependencies.RoactRodux

local Button = UIBlox.App.Button.Button
local ButtonType = UIBlox.App.Button.Enum.ButtonType
local Images = UIBlox.App.ImageSet.Images
local StyledTextLabel = UIBlox.App.Text.StyledTextLabel
local withStyle = UIBlox.Style.withStyle
local LoadableImage = UIBlox.App.Loading.LoadableImage

local getFFlagContactsListEntryUpdatedTruncationFix = require(ContactImporter.Flags.getFFlagContactsListEntryUpdatedTruncationFix)

local NavigateDown = NavigationRodux.Thunks.NavigateDown
local FFlagSignalsNavP3Dispatch = require(parent.SharedFlags).FFlagSignalsNavP3Dispatch

local navigationCommands =
	if FFlagSignalsNavP3Dispatch then require(parent.RobloxAppNavigation).NavigationCommands else nil

local ContactsListEntry = Roact.PureComponent:extend("ContactsListEntry")

ContactsListEntry.defaultProps = {
	contextualInfo = "",
	contactName = "",
	hasDivider = false,
}

function ContactsListEntry:init()
	self:setState({
		clicked = false,
		contactNameOffset = 0,
	})

	function self.addButtonSizeChanged(guiObject)
		self:setState({
			contactNameOffset = 0 - (guiObject.AbsoluteSize.X + 10),
		})
	end

	function self.requestContactFriendship()
		local props = self.props
		props.requestFriendship(props.contactId)
	end

	function self.openProfilePeekView()
		local props = self.props
		self.props.navigateToProfile({
			name = AppPage.ProfilePlatform,
			detail = props.contactId,
			extraProps = { profileType = Constants.CONTACT },
		})
	end
end

function ContactsListEntry:render()
	local props = self.props
	local flag = not props.hasSentRequest

	return withStyle(function(p)
		return Roact.createElement("Frame", {
			Name = props.deviceContactId,
			Size = UDim2.new(1, 0, 0, 72),
			BorderSizePixel = 0,
			BackgroundTransparency = 1,
			LayoutOrder = self.props.layoutOrder,
		}, {
			entryContent = Roact.createElement("Frame", {
				Size = UDim2.new(1, 0, 1, 0),
				BackgroundTransparency = 1,
			}, {
				layout = Roact.createElement("UIListLayout", {
					SortOrder = Enum.SortOrder.LayoutOrder,
					FillDirection = Enum.FillDirection.Horizontal,
					VerticalAlignment = Enum.VerticalAlignment.Center,
					Padding = UDim.new(0, 1),
				}),
				headshotThumbnailContainer = Roact.createElement("Frame", {
					Size = UDim2.new(0, 64, 0, 64),
					LayoutOrder = 1,
					BackgroundTransparency = 1,
				}, {
					Roact.createElement("ImageButton", {
						Size = UDim2.new(1, 0, 1, 0),
						BackgroundTransparency = 1,
						[Roact.Event.Activated] = self.openProfilePeekView,
					}, {
						headshotThumbnailImage = Roact.createElement(LoadableImage, {
							Size = UDim2.new(0, 64, 0, 64),
							Image = props.headshotThumbnailUrl,
							onLoaded = function() end,
							BackgroundTransparency = 1,
							useShimmerAnimationWhileLoading = true,
							showFailedStateWhenLoadingFailed = true,
						}),
					}),
				}),
				headshotPadding = Roact.createElement("Frame", {
					Size = UDim2.new(0, 12, 1, 0),
					BackgroundTransparency = 1,
					LayoutOrder = 2,
				}),
				middleTextGroup = Roact.createElement("TextButton", {
					Size = UDim2.new(1, -123, 1, 0),
					Text = "",
					BackgroundTransparency = 1,
					[Roact.Event.Activated] = self.openProfilePeekView,
					LayoutOrder = 3,
				}, {
					layout = Roact.createElement("UIListLayout", {
						SortOrder = Enum.SortOrder.LayoutOrder,
						VerticalAlignment = Enum.VerticalAlignment.Center,
					}),
					contactNameLabel = if getFFlagContactsListEntryUpdatedTruncationFix()
						then Roact.createElement(StyledTextLabel, {
							size = UDim2.new(1, self.state.contactNameOffset, 0, 20),
							colorStyle = p.Theme.TextEmphasis,
							fontStyle = p.Font.Header2,
							lineHeight = 1,
							text = props.contactName,
							fluidSizing = false,
							richText = false,
							textWrapped = false,
							textXAlignment = Enum.TextXAlignment.Left,
							textYAlignment = Enum.TextYAlignment.Bottom,
							textTruncate = Enum.TextTruncate.AtEnd,
							layoutOrder = 1,
						})
						else Roact.createElement(StyledTextLabel, {
							automaticSize = Enum.AutomaticSize.Y,
							colorStyle = p.Theme.TextEmphasis,
							fontStyle = p.Font.Header2,
							lineHeight = 1,
							text = props.contactName,
							textXAlignment = Enum.TextXAlignment.Left,
							textYAlignment = Enum.TextYAlignment.Bottom,
							layoutOrder = 1,
						}),
				}),

				requestContactButton = if flag
					then Roact.createElement(Button, {
						buttonType = ButtonType.PrimarySystem,
						icon = Images["icons/actions/friends/friendAdd"],
						size = UDim2.fromOffset(44, 36),
						onActivated = self.requestContactFriendship,
						layoutOrder = 4,
						[Roact.Change.AbsoluteSize] =
							if getFFlagContactsListEntryUpdatedTruncationFix() then self.addButtonSizeChanged else nil,
					})
					else Roact.createElement(Button, {
						buttonType = ButtonType.Secondary,
						icon = Images["icons/actions/friends/friendpending"],
						size = UDim2.fromOffset(44, 36),
						onActivated = function() end,
						isDisabled = true,
						layoutOrder = 4,
						[Roact.Change.AbsoluteSize] =
							if getFFlagContactsListEntryUpdatedTruncationFix() then self.addButtonSizeChanged else nil,
					}),
			}),

			divider = if props.hasDivider
				then Roact.createElement("Frame", {
					Size = UDim2.new(1, 0, 0, 1),
					Position = UDim2.new(0, 0, 1, 0),
					BorderSizePixel = 0,
					BackgroundColor3 = p.Theme.Divider.Color,
					BackgroundTransparency = p.Theme.Divider.Transparency,
				})
				else nil,
		})
	end)
end

local function mapDispatchToProps(callback)
	return {
		navigateToProfile = function(p)
			if FFlagSignalsNavP3Dispatch then
				navigationCommands.down(navigationCommands.fromLegacyPage(p))
			else
				callback(NavigateDown(p))
			end
		end,
	}
end

return RoactRodux.connect(nil, mapDispatchToProps)(ContactsListEntry)