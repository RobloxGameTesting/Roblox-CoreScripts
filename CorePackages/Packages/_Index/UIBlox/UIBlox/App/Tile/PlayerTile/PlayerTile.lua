local App = script:FindFirstAncestor("App")
local parent = App.Parent

local core = parent.Core
local parent2 = parent.Parent

local t = require(parent2.t)
local Roact = require(parent2.Roact)
local LuauPolyfill = require(parent2.LuauPolyfill)
local Object = LuauPolyfill.Object
local Cryo = require(parent2.Cryo)
local Dictionary = Cryo.Dictionary
local List = Cryo.List

local Images = require(App.ImageSet.Images)
local validateImageSetData = require(core.ImageSet.Validator.validateImageSetData)
local ControlState = require(core.Control.Enum.ControlState)
local withStyle = require(core.Style.withStyle)
local getContentStyle = require(core.Button.getContentStyle)
local PlayerTileButton = require(App.Tile.PlayerTile.PlayerTileButton)
local PlayerContext = require(App.Indicator.PlayerContext)
local SpringAnimatedItem = require(parent.Utility.SpringAnimatedItem)

local validateFontInfo = require(core.Style.Validator.validateFontInfo)
local validateTypographyInfo = require(parent.Core.Style.Validator.validateTypographyInfo)

local Tile = require(App.Tile.BaseTile.Tile)

local PlayerTile = Roact.PureComponent:extend("PlayerTile")

local union = t.union(t.string, validateImageSetData)
PlayerTile.validateProps = t.strictInterface({
	title = t.optional(t.string),

	subtitle = t.optional(t.string),

	subtitleFontStyle = t.optional(t.union(validateFontInfo, validateTypographyInfo)),

	hasVerifiedBadge = t.optional(t.boolean),

	Selectable = t.optional(t.boolean),

	thumbnail = t.optional(t.union(t.string, t.table)),

	buttons = t.optional(t.array(t.strictInterface({
		icon = t.optional(union),
		onActivated = t.optional(t.callback),
		isSecondary = t.optional(t.boolean),
		isDisabled = t.optional(t.boolean),
	}))),

	relevancyInfo = t.strictInterface({
		text = t.optional(t.string),
		icon = t.optional(t.union(t.string, t.table)),
		iconSize = t.optional(t.UDim2),
		iconColor = t.optional(t.Color3),
		iconTransparency = t.optional(t.number),
		onActivated = t.optional(t.callback),
		fontStyle = t.optional(t.union(validateFontInfo, validateTypographyInfo)),
		horizontalAlignment = t.optional(t.EnumItem),
		textXAlignment = t.optional(t.EnumItem),
	}),

	tileSize = t.optional(t.UDim2),

	thumbnailFrameSize = t.optional(t.UDim2),

	isCircular = t.optional(t.boolean),

	horizontalAlignment = t.optional(t.EnumItem),

	footerTopPadding = t.optional(t.integer),

	onActivated = t.optional(t.callback),
	forwardedRef = t.optional(t.table),
	openTypeFeatures = t.optional(t.string),

	isRoactGamepadEnabled = t.optional(t.boolean),
	buttonRef = t.optional(t.table),
})

PlayerTile.defaultProps = {
	buttons = {},
	relevancyInfo = {},
	tileSize = UDim2.new(0, 150, 0, 150),
	onActivated = function() end,
	Selectable = false,
	isCircular = false,
	openTypeFeatures = nil,
	isRoactGamepadEnabled = true,
}

local springOptions = {
	dampingRatio = 1,
	frequency = 4,
}

local v = { [ControlState.Default] = "SystemPrimaryContent" }

local component_assetsvignette_246 = Images["component_assets/vignette_246"]

local function footer(data) -- 1 equivalent call inferred from this helper
	return withStyle(function(p)
		local tokens = p.Tokens

		local props = Object.assign({}, {
			fontStyle =
				if data.playerContext.onActivated then tokens.Typography.CaptionMedium else tokens.Typography.BodySmall,
			iconTextSpacing = tokens.Size.Size_100,
			iconPadding = 0,
			iconSize = UDim2.fromOffset(tokens.Size.Size_300, tokens.Size.Size_300),
			textHeight = tokens.Size.Size_700,
			horizontalAlignment = data.horizontalAlignment,
			textXAlignment = data.textXAlignment,
		}, data.playerContext)

		return Roact.createElement("Frame", {
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
		}, {
			PlayerContext = Roact.createElement(PlayerContext, props),
		})
	end)
end

local function thumbnailOverlayComponents(data) -- 1 equivalent call inferred from this helper
	return withStyle(function(p)
		local tokens = p.Tokens

		local size_200 = tokens.Size.Size_200
		local size_200_2 = tokens.Size.Size_200
		local size_900 = tokens.Size.Size_900

		local contentStyle = getContentStyle(v, data.controlState, p)
		return Roact.createElement("Frame", {
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 1, 0),
		}, {
			ButtonBackgroundGradient = not data.isCircular
				and not Cryo.isEmpty(data.buttons)
				and Roact.createElement("Frame", {
					Size = UDim2.new(1, 0, 0, size_900 + size_200 * 2),
					AnchorPoint = Vector2.new(0, 1),
					Position = UDim2.new(0, 0, 1, 0),
					LayoutOrder = 1,
				}, {
					UIGradient = Roact.createElement("UIGradient", {
						Rotation = 90,
						Color = ColorSequence.new({
							ColorSequenceKeypoint.new(0, p.Theme.BackgroundUIContrast.Color),
							ColorSequenceKeypoint.new(1, p.Theme.BackgroundUIContrast.Color),
						}),
						Transparency = NumberSequence.new({
							NumberSequenceKeypoint.new(0, 1),
							NumberSequenceKeypoint.new(1, p.Theme.BackgroundUIContrast.Transparency),
						}),
					}),
					UICorner = Roact.createElement("UICorner", { CornerRadius = UDim.new(0, 8) }),
				}),
			HoverTransparency = Roact.createElement(SpringAnimatedItem.AnimatedImageLabel, {
				springOptions = springOptions,
				animatedValues = {
					imageTransparency = if data.mouseEntered then 0.6 else 1,
				},
				mapValuesToProps = function(props)
					return { ImageTransparency = props.imageTransparency }
				end,
				regularProps = {
					Size = UDim2.new(1, 0, 1, 0),
					BackgroundTransparency = 1,
					Image = component_assetsvignette_246.Image,
					ImageRectSize = component_assetsvignette_246.ImageRectSize,
					ImageRectOffset = component_assetsvignette_246.ImageRectOffset,
					ImageColor3 = contentStyle.Color,
					ImageTransparency = 0,
					LayoutOrder = 2,
					[Roact.Event.MouseEnter] = data.hoverMouseEnter,
					[Roact.Event.MouseLeave] = data.hoverMouseLeave,
				},
			}, {
				corner = Roact.createElement("UICorner", {
					CornerRadius = if data.isCircular then UDim.new(0.5, 0) else UDim.new(0, 8),
				}),
			}),
			ButtonContainer = Roact.createElement("Frame", {
				BackgroundTransparency = 1,
				Size = UDim2.new(1, 0, 1, 0),
				ZIndex = 2,
			}, {
				PlayerTileButtons = Roact.createElement(
					"Frame",
					{
						BackgroundTransparency = 1,
						Position = UDim2.new(1, 0, 1, 0),
						Size = UDim2.new(0, data.tileSize.X.Offset - size_200 * 2, 0, size_900),
						AnchorPoint = Vector2.new(1, 1),
						LayoutOrder = 3,
						ZIndex = 2,
					},
					List.join(
						List.map(data.buttons, function(props)
							return Roact.createElement(PlayerTileButton, {
								buttonHeight = size_900,
								outerButtonPadding = size_200,
								tileSize = data.tileSize,
								icon = props.icon,
								isSecondary = props.isSecondary,
								isDisabled = props.isDisabled,
								onActivated = props.onActivated,
								mouseEnter = data.hoverMouseEnter,
								mouseLeave = data.hoverMouseLeave,
								isRoactGamepadEnabled = data.isRoactGamepadEnabled,
							})
						end),
						{
							Roact.createElement("UIListLayout", {
								HorizontalAlignment = Enum.HorizontalAlignment.Right,
								Padding = UDim.new(0, size_200_2),
								FillDirection = Enum.FillDirection.Horizontal,
							}),
						}
					)
				),
				UIPadding = Roact.createElement("UIPadding", {
					PaddingBottom = UDim.new(0, size_200),
					PaddingRight = UDim.new(0, size_200),
				}),
			}),
		})
	end)
end

function PlayerTile:init()
	self.firstButtonIcon = Roact.createRef()
	self.secondButtonIcon = Roact.createRef()
	self.mouseEntered = false
	self.state = {
		controlState = ControlState.Initialize,
		mouseEntered = false,
	}

	function self.onStateChanged(p, controlState)
		self:setState({ controlState = controlState })
		if self.props.onStateChanged then
			self.props.onStateChanged(p, controlState)
		end
	end

	function self.hoverMouseEnter()
		self:setState({ mouseEntered = true })
	end

	function self.hoverMouseLeave()
		self:setState({ mouseEntered = false })
	end
end

function PlayerTile:render()
	local tileSize = self.props.tileSize
	local title = self.props.title
	local onActivated = self.props.onActivated
	local thumbnail = self.props.thumbnail

	return withStyle(function(p)
		local tokens = p.Tokens
		local subtitleFontStyle = self.props.subtitleFontStyle or tokens.Typography.CaptionMedium
		local footerTopPadding = self.props.footerTopPadding or tokens.Size.Size_100

		return Roact.createElement("Frame", {
			Size = tileSize,
			BackgroundTransparency = 1,
			LayoutOrder = 1,
			[Roact.Ref] = self.props.forwardedRef,
		}, {
			Tile = Roact.createElement(Tile, {
				textButtonRef = self.props.buttonRef,
				footer = footer({ -- inferred equivalent call
					playerContext = if self.props.Selectable
						then Dictionary.join(self.props.relevancyInfo, { Selectable = false })
						else self.props.relevancyInfo,
					controlState = self.state.controlState,
				}),
				Selectable = self.props.Selectable,
				hasRoundedCorners = true,
				innerPadding = 0,
				titleTopPadding = tokens.Size.Size_200,
				subtitleTopPadding = tokens.Size.Size_50,
				footerTopPadding = footerTopPadding,
				name = title,
				nameTextColor = tokens.Color.Content.Emphasis.Color3,
				titleRichText = true,
				titleFontStyle = tokens.Typography.TitleLarge,
				hasVerifiedBadge = self.props.hasVerifiedBadge,
				titleTextLineCount = 1,
				subtitle = self.props.subtitle,
				subtitleFontStyle = subtitleFontStyle,
				onActivated = onActivated,
				thumbnail = thumbnail,
				backgroundImage = Images[p.Theme.PlayerBackgroundDefault.Image],
				thumbnailOverlayComponents = thumbnailOverlayComponents(Dictionary.join(self.props, { -- inferred equivalent call
					hoverMouseEnter = self.hoverMouseEnter,
					hoverMouseLeave = self.hoverMouseLeave,
					mouseEntered = self.state.mouseEntered,
				})),
				addSubtitleSpace = title == nil,
				isCircular = self.props.isCircular,
				horizontalAlignment = self.props.horizontalAlignment,
				thumbnailFrameSize = self.props.thumbnailFrameSize,
				openTypeFeatures = self.props.openTypeFeatures,
			}),
		})
	end)
end

return Roact.forwardRef(function(p, forwardedRef)
	return Roact.createElement(
		PlayerTile,
		Dictionary.join(p, { forwardedRef = forwardedRef })
	)
end)