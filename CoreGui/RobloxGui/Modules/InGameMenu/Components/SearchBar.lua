local CorePackages = game:GetService("CorePackages")
local UserInputService = game:GetService("UserInputService")

local InGameMenuDependencies = require(CorePackages.Packages.InGameMenuDependencies)
local Roact = InGameMenuDependencies.Roact
local t = InGameMenuDependencies.t
local UIBlox = InGameMenuDependencies.UIBlox
local Cryo = InGameMenuDependencies.Cryo

local withFoundationOrUIBloxStyle = require(CorePackages.Workspace.Packages.CoreGuiCommon).withFoundationOrUIBloxStyle
local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel
local Images = UIBlox.App.ImageSet.Images

local Foundation = require(CorePackages.Packages.Foundation)
local Icon = Foundation.Icon
local IconSize = Foundation.Enums.IconSize
local normalizeFontFace = Foundation.Utility.normalizeFontFace
local SharedFlags = require(CorePackages.Workspace.Packages.SharedFlags)
local FFlagCoreUiMigrateUIBloxToFoundation = SharedFlags.FFlagCoreUiMigrateUIBloxToFoundation

local parent = script.Parent.Parent
local withLocalization = require(parent.Localization.withLocalization)

local SearchBar = Roact.PureComponent:extend("SearchBar")

SearchBar.validateProps = t.interface({
	size = t.UDim2,
	text = t.optional(t.string),
	onTextChanged = t.optional(t.callback),
	onFocused = t.optional(t.callback),
	onCancelled = t.optional(t.callback),
	onFocusLost = t.optional(t.callback),
	autoCaptureFocus = t.optional(t.boolean),
	zIndex = t.optional(t.number),
	visible = t.optional(t.boolean),
})

SearchBar.defaultProps = {
	size = UDim2.fromScale(1, 1),
	autoCaptureFocus = false,
	visible = true,
}

function SearchBar:init()
	self.textboxRef = Roact.createRef()

	function self.onAbsoluteSizeChanged(guiObject)
		local flag = false
		if self.width ~= guiObject.AbsoluteSize.X then
			self.width = guiObject.AbsoluteSize.X
			flag = true
		end

		if self.height ~= guiObject.AbsoluteSize.Y then
			self.height = guiObject.AbsoluteSize.Y
			flag = true
		end

		if flag then
			self:setState({
				width = self.width - 2,
				height = self.height - 2,
			})
		end
	end

	function self.searchTextChanged(guiObject)
		if self.props.onTextChanged then
			self.props.onTextChanged(guiObject.Text)
		end
	end

	function self.searchBoxFocused(_)
		if self.props.onFocused then
			self.props.onFocused()
		end
	end

	function self.searchCancel()
		if self.props.onCancelled then
			self.props.onCancelled()
		end
	end

	function self.onFocusLost()
		if self.props.onFocusLost then
			self.props.onFocusLost()
		end
	end

	function self.onTextboxTouchTap()
		if self.props.onTextboxTouchTap then
			self.props.onTextboxTouchTap()
		end
	end
end

function SearchBar:willUpdate(p)
	if self.props.autoCaptureFocus and self.props.visible == false and p.visible then
		self:focus()
	end
end

function SearchBar:didMount()
	if self.props.autoCaptureFocus and self.props.visible then
		self:focus()
	end
end

function SearchBar:focus()
	if self.textboxRef then
		self.textboxRef.current:CaptureFocus()
	end
end

function SearchBar:render()
	return withFoundationOrUIBloxStyle(function(tokens)
		return {
			Tokens = tokens,
			Theme = {
				TextEmphasis = {
					Color = tokens.Color.Content.Emphasis.Color3,
					Transparency = tokens.Color.Content.Emphasis.Transparency,
				},
				TextDefault = {
					Color = tokens.Color.Content.Default.Color3,
					Transparency = tokens.Color.Content.Default.Transparency,
				},
			},
			Font = {
				BaseSize = 1,
				Body = {
					Font = tokens.Typography.BodyLarge.Font,
					RelativeSize = tokens.Typography.BodyLarge.FontSize,
				},
			},
		}
	end, function(data)
		return withLocalization({
			search = "CoreScripts.InGameMenu.InviteFriends.Search",
			cancel = "CoreScripts.InGameMenu.Cancel",
		})(function(p)
			local body = data.Font.Body
			local textSize = data.Font.BaseSize * body.RelativeSize
			local fontBody = data.Font.Body
			local textSize2 = data.Font.BaseSize * fontBody.RelativeSize

			local props = {
				BackgroundTransparency = 1,
				GroupTransparency = 0.5,
				Size = self.props.size,
				ZIndex = self.props.zIndex,
				Visible = self.props.visible,
				[Roact.Ref] = self.props.forwardRef or Roact.createRef(),
			}

			local platform = UserInputService:GetPlatform()

			local textInputType
			if platform == Enum.Platform.Android then
				textInputType = Enum.TextInputType.PasswordShown
			else
				textInputType = Enum.TextInputType.NoSuggestions
			end

			return Roact.createElement("CanvasGroup", props, {
				SearchPanelLayout = Roact.createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Horizontal,
					HorizontalAlignment = Enum.HorizontalAlignment.Left,
					SortOrder = Enum.SortOrder.LayoutOrder,
					VerticalAlignment = Enum.VerticalAlignment.Center,
					Padding = UDim.new(0, 9),
				}),
				SearchBorder = Roact.createElement("Frame", {
					Size = UDim2.new(1, -66, 0, 38),
					BackgroundColor3 = Color3.fromRGB(136, 136, 136),
					BackgroundTransparency = 0.8,
					[Roact.Change.AbsoluteSize] = self.onAbsoluteSizeChanged,
				}, {
					BorderRadius = Roact.createElement("UICorner", { CornerRadius = UDim.new(0, 4) }),
					SearchContainer = Roact.createElement("Frame", {
						BackgroundTransparency = 0,
						Size = UDim2.fromOffset(self.state.width, self.state.height),
						BackgroundColor3 = Color3.new(0, 0, 0),
						Position = UDim2.fromOffset(1, 1),
					}, {
						SearchContainerLayout = Roact.createElement("UIListLayout", {
							FillDirection = Enum.FillDirection.Horizontal,
							HorizontalAlignment = Enum.HorizontalAlignment.Left,
							SortOrder = Enum.SortOrder.LayoutOrder,
							VerticalAlignment = Enum.VerticalAlignment.Center,
							Padding = UDim.new(0, 10),
						}),
						Padding = Roact.createElement("UIPadding", {
							PaddingLeft = UDim.new(0, 12),
							PaddingRight = UDim.new(0, 12),
						}),
						BorderRadius = Roact.createElement("UICorner", {
							CornerRadius = UDim.new(0, 4),
						}),
						SearchImage = if FFlagCoreUiMigrateUIBloxToFoundation
							then Roact.createElement(Icon, {
								name = "icons/common/search_small",
								size = IconSize.Medium,
								LayoutOrder = 1,
							})
							else Roact.createElement(ImageSetLabel, {
								LayoutOrder = 1,
								BackgroundTransparency = 1,
								Image = Images["icons/common/search_small"],
								Size = UDim2.fromOffset(18, 18),
							}),
						SearchInput = Roact.createElement("TextBox", {
							LayoutOrder = 2,
							BackgroundTransparency = 1,
							Size = UDim2.new(1, -28, 0, 20),
							FontFace = normalizeFontFace(data.Tokens.Typography.BodyLarge.Font),
							Text = self.props.text or "",
							TextInputType = textInputType,
							TextSize = textSize2,
							TextColor3 = data.Theme.TextEmphasis.Color,
							TextXAlignment = Enum.TextXAlignment.Left,
							PlaceholderText = p.search,
							PlaceholderColor3 = data.Theme.TextDefault.Color,
							ClearTextOnFocus = false,
							ClipsDescendants = true,
							[Roact.Change.Text] = self.searchTextChanged,
							[Roact.Event.Focused] = self.searchBoxFocused,
							[Roact.Event.FocusLost] = self.onFocusLost,
							[Roact.Ref] = self.textboxRef,
							[Roact.Event.TouchTap] = self.onTextboxTouchTap,
						}),
					}),
				}),
				CancelButton = Roact.createElement("TextButton", {
					LayoutOrder = 2,
					BackgroundTransparency = 1,
					Size = UDim2.fromOffset(57, 20),
					FontFace = normalizeFontFace(data.Tokens.Typography.BodyLarge.Font),
					TextSize = textSize,
					Text = p.cancel,
					TextColor3 = data.Theme.TextEmphasis.Color,
					[Roact.Event.Activated] = self.searchCancel,
				}),
			})
		end)
	end)
end

return Roact.forwardRef(function(p, forwardRef)
	return Roact.createElement(
		SearchBar,
		Cryo.Dictionary.join(p, { forwardRef = forwardRef })
	)
end)