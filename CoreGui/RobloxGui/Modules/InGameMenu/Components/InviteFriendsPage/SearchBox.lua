local CorePackages = game:GetService("CorePackages")

local InGameMenuDependencies = require(CorePackages.Packages.InGameMenuDependencies)
local Roact = InGameMenuDependencies.Roact
local t = InGameMenuDependencies.t
local UIBlox = InGameMenuDependencies.UIBlox

local withFoundationOrUIBloxStyle = require(CorePackages.Workspace.Packages.CoreGuiCommon).withFoundationOrUIBloxStyle
local Foundation = require(CorePackages.Packages.Foundation)
local normalizeFontFace = Foundation.Utility.normalizeFontFace
local SharedFlags = require(CorePackages.Workspace.Packages.SharedFlags)
local FFlagCoreUiMigrateUIBloxToFoundation = SharedFlags.FFlagCoreUiMigrateUIBloxToFoundation

local fn = if FFlagCoreUiMigrateUIBloxToFoundation
	then Foundation.UNSTABLE.withCursorMigration
	else UIBlox.App.SelectionImage.withSelectionCursorProvider

local v =
	if FFlagCoreUiMigrateUIBloxToFoundation then Foundation.Enums.CursorType else UIBlox.App.SelectionImage.CursorKind

local Package = script.Parent.Parent.Parent

local Assets = require(Package.Resources.Assets)
local withLocalization = require(Package.Localization.withLocalization)

local ThemedTextLabel = require(Package.Components.ThemedTextLabel)

local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel
local Image = Foundation.Image

local SearchBox = Roact.PureComponent:extend("SearchBox")

SearchBox.validateProps = t.strictInterface({
	Size = t.UDim2,
	Position = t.UDim2,
	AnchorPoint = t.Vector2,
	searchUpdated = t.callback,
	searchCleared = t.callback,
	itemRef = t.optional(t.table),
})

function SearchBox:init()
	self.state = { searchText = "" }
end

function SearchBox:renderWithSelectionCursor(callback)
	return withLocalization({ searchPlaceholder = "CoreScripts.InGameMenu.InviteFriends.Search" })(function(p)
		return withFoundationOrUIBloxStyle(function(tokens)
			return {
				Tokens = tokens,
				Theme = {
					TextEmphasis = {
						Color = tokens.Color.Content.Emphasis.Color3,
						Transparency = tokens.Color.Content.Emphasis.Transparency,
					},
					IconEmphasis = {
						Color = tokens.Color.Content.Emphasis.Color3,
						Transparency = tokens.Color.Content.Emphasis.Transparency,
					},
					BackgroundUIContrast = {
						Color = tokens.Color.OverMedia.OverMedia_0.Color3,
						Transparency = tokens.Color.OverMedia.OverMedia_0.Transparency,
					},
					Divider = {
						Color = tokens.Color.Stroke.Emphasis.Color3,
						Transparency = tokens.Color.Stroke.Emphasis.Transparency,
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
		end, function(props)
			local textEmphasis = props.Theme.TextEmphasis
			local body = props.Font.Body

			local visible = self.state.searchText ~= ""
			local sum = 49
			if visible then
				sum += 46
			end

			local clearButton = Roact.createElement("TextButton", {
				Size = UDim2.fromOffset(32, 32),
				Position = UDim2.new(1, -7, 0.5, 0),
				AnchorPoint = Vector2.new(1, 0.5),
				BackgroundTransparency = 1,
				Visible = visible,
				SelectionImageObject = callback(v.SmallPill),
				Selectable = true,
				[Roact.Event.Activated] = function()
					self:setState({ searchText = "" })
					self.props.searchCleared()
				end,
			}, {
				UIPadding = Roact.createElement("UIPadding", {
					PaddingLeft = UDim.new(0, 7),
					PaddingRight = UDim.new(0, 7),
					PaddingTop = UDim.new(0, 7),
					PaddingBottom = UDim.new(0, 7),
				}),
				ClearImage = if FFlagCoreUiMigrateUIBloxToFoundation
					then Roact.createElement(Image, {
						Size = UDim2.fromScale(1, 1),
						Image = Assets.Images.ClearIcon.Image,
						imageRect = {
							offset = Assets.Images.ClearIcon.ImageRectOffset,
							size = Assets.Images.ClearIcon.ImageRectSize,
						},
						imageStyle = { Color3 = props.Theme.IconEmphasis.Color, Transparency = 0 },
					})
					else Roact.createElement(ImageSetLabel, {
						Size = UDim2.fromScale(1, 1),
						BackgroundTransparency = 1,
						Image = Assets.Images.ClearIcon,
						ImageColor3 = props.Theme.IconEmphasis.Color,
						Selectable = false,
					}),
			})

			return Roact.createElement(ImageSetLabel, {
				BackgroundTransparency = 1,
				Size = self.props.Size,
				Position = self.props.Position,
				AnchorPoint = self.props.AnchorPoint,

				Image = Assets.Images.RoundedRect.Image,
				ImageColor3 = props.Theme.BackgroundUIContrast.Color,
				ImageTransparency = props.Theme.BackgroundUIContrast.Transparency,
				ScaleType = Assets.Images.RoundedRect.ScaleType,
				SliceCenter = Assets.Images.RoundedRect.SliceCenter,
			}, {
				Border = Roact.createElement(ImageSetLabel, {
					Size = UDim2.new(1, 0, 1, 0),
					BackgroundTransparency = 1,
					Image = Assets.Images.RoundedRectBorder.Image,
					SliceCenter = Assets.Images.RoundedRectBorder.SliceCenter,
					ScaleType = Assets.Images.RoundedRectBorder.ScaleType,
					ImageColor3 = props.Theme.Divider.Color,
					ImageTransparency = props.Theme.Divider.Transparency,
				}),

				SearchIcon = if FFlagCoreUiMigrateUIBloxToFoundation
					then Roact.createElement(Image, {
						Size = UDim2.new(0, 16, 0, 16),
						Position = UDim2.new(0, 22, 0.5, 0),
						AnchorPoint = Vector2.new(0.5, 0.5),
						Image = Assets.Images.SearchIcon.Image,
						imageRect = {
							offset = Assets.Images.SearchIcon.ImageRectOffset,
							size = Assets.Images.SearchIcon.ImageRectSize,
						},
						imageStyle = { Color3 = props.Theme.IconEmphasis.Color, Transparency = 0 },
					})
					else Roact.createElement(ImageSetLabel, {
						BackgroundTransparency = 1,
						Size = UDim2.new(0, 16, 0, 16),
						Position = UDim2.new(0, 22, 0.5, 0),
						AnchorPoint = Vector2.new(0.5, 0.5),
						Image = Assets.Images.SearchIcon,
						ImageColor3 = props.Theme.IconEmphasis.Color,
					}),

				TextBox = Roact.createElement("TextBox", {
					Size = UDim2.new(1, -sum, 1, 0),
					Position = UDim2.new(0, 44, 0, 0),
					PlaceholderText = "",
					Text = self.state.searchText,
					ClearTextOnFocus = false,
					BackgroundTransparency = 1,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextYAlignment = Enum.TextYAlignment.Center,

					TextColor3 = textEmphasis.Color,
					TextTransparency = textEmphasis.Transparency,
					FontFace = normalizeFontFace(props.Tokens.Typography.BodyLarge.Font),
					TextSize = body.RelativeSize * props.Font.BaseSize,
					TextWrapped = false,

					SelectionImageObject = callback(v.InputFields),

					[Roact.Change.Text] = function(guiObject)
						if self.state.searchText ~= guiObject.Text then
							self:setState({ searchText = guiObject.Text })
							self.props.searchUpdated(guiObject.Text)
						end
					end,
					[Roact.Ref] = self.props.itemRef,
				}),

				PlaceholderText = Roact.createElement(ThemedTextLabel, {
					themeKey = "TextEmphasis",
					fontKey = "Body",
					Text = p.searchPlaceholder,
					Size = UDim2.new(1, -44, 1, 0),
					Position = UDim2.new(0, 44, 0, 0),
					TextTransparency = 0.5,
					TextXAlignment = Enum.TextXAlignment.Left,
					ZIndex = 2,
					Visible = self.state.searchText == "",
				}),

				ClearButton = clearButton,
			})
		end)
	end)
end

function SearchBox:render()
	return fn(function(callback)
		return self:renderWithSelectionCursor(callback)
	end)
end

return SearchBox