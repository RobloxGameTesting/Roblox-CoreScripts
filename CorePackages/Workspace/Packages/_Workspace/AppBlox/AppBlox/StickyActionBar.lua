local AppBlox = script:FindFirstAncestor("AppBlox")
local parent = AppBlox.Parent
local UIBlox = require(parent.UIBlox)

local t = require(parent.t)
local Roact = require(parent.Roact)
local GetTextSize = require(parent.Style).GetTextSize
local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel
local StyledTextLabel = UIBlox.App.Text.StyledTextLabel
local validateImage = UIBlox.Core.ImageSet.Validator.validateImage
local IconSize = UIBlox.App.ImageSet.Enum.IconSize
local getIconSize = UIBlox.App.ImageSet.getIconSize
local withStyle = UIBlox.Core.Style.withStyle

local ActionBar = UIBlox.App.Button.ActionBar

local fFlagUIBloxEnableActionBarButtonOverride = require(parent.SharedFlags).UIBlox.FFlagUIBloxEnableActionBarButtonOverride
local v = game:DefineFastFlag(
	"LuaAppFixUnifiedPlayButtonStickyActionBar",
	false
) and fFlagUIBloxEnableActionBarButtonOverride

local iconSize = getIconSize(IconSize.Large)

local StickyActionBar = Roact.PureComponent:extend("StickyActionBar")

StickyActionBar.validateProps = t.strictInterface({
	actionBarProps = t.optional(t.table),

	actionBarWidth = t.optional(t.number),

	infoProps = t.optional(t.strictInterface({
		title = t.string,

		icon = t.optional(validateImage),

		enableInfoAtStart = t.optional(t.boolean),

		infoSectionWidth = t.optional(t.integer),
	})),

	width = t.optional(t.integer),

	layoutOrder = t.optional(t.integer),
})

StickyActionBar.defaultProps = {
	actionBarProps = nil,
	actionBarWidth = 380,
	infoProps = nil,
	layoutOrder = 1,
	width = nil,
}

function StickyActionBar:init()
	self.state = { containerWidth = nil }
	function self.onContainerSizeChange(guiObject)
		self:setState(function(_, _)
			return { containerWidth = guiObject.AbsoluteSize.X }
		end)
	end

	local function fn(): UDim2 -- 3 equivalent calls inferred from this helper
		return UDim2.fromOffset(self.props.actionBarWidth, 48)
	end

	local function fn2(width: number, hasActionBarProps, infoProps) -- 1 equivalent call inferred from this helper
		if infoProps and infoProps.infoSectionWidth then
			return infoProps.infoSectionWidth
		end
		local offset = fn().X.Offset -- inferred equivalent call

		return hasActionBarProps and width - 80 - offset or width - 80
	end

	local function fn3(width: number, p, hasActionBarProps, flag)
		if flag or not hasActionBarProps then
			return {
				horizontalAlignment = Enum.HorizontalAlignment.Left,
				left = 24,
				right = 24,
			}
		end
		local v = (width - p) / 2

		local v2 = if width < 1280 then 24 else 80

		local offset = fn().X.Offset -- inferred equivalent call
		v = math.max(offset + v2, v)
		return {
			left = v - offset,
			right = 24,
		}
	end

	local function fn4(title, header2, p) -- 1 equivalent call inferred from this helper
		local baseSize = p.Font.BaseSize
		local product = header2.RelativeSize * baseSize
		local vector2 = Vector2.new(10000, 10000)
		return GetTextSize(title, product, header2.Font, vector2).X
	end

	function self.getLayoutConfig(width, hasActionBarProps, infoProps, p: number, title, header2, p2)
		local v = if self.props.infoProps and self.props.infoProps.enableInfoAtStart then true else false
		local sum = fn4(title, header2, p2) + p + (p > 0 and 12 or 0) -- inferred equivalent call
		local layoutOrder = v and {
			infoSection = 1,
			actionBarSection = 2,
		} or {
			infoSection = 2,
			actionBarSection = 1,
		}
		return {
			layoutOrder = layoutOrder,
			infoHorizontalAlignment = Enum.HorizontalAlignment.Left,
			infoSectionWidth = fn2(width, hasActionBarProps, infoProps), -- inferred equivalent call
			infoSectionPadding = fn3(width, sum, hasActionBarProps, v),
			actionBarSectionSize = fn(), -- inferred equivalent call
			actionBarSectionMarginOverride = { left = 0, right = 0, top = 0, bottom = 0 },
		}
	end
end

function StickyActionBar:render()
	local hasActionBarProps = self.props.actionBarProps ~= nil
	local hasInfoProps = self.props.infoProps ~= nil
	local width = self.props.width or self.state.containerWidth
	assert(hasActionBarProps or hasInfoProps, "Either actionbar or info should be present!")
	return withStyle(function(p)
		local v2 = hasInfoProps and self.props.infoProps.icon and iconSize or 0
		local title = hasInfoProps and self.props.infoProps.title or ""
		local header2 = p.Font.Header2
		local layoutConfig = self.getLayoutConfig(
			width or 0,
			hasActionBarProps,
			self.props.infoProps,
			v2,
			title,
			header2,
			p
		)
		return self:renderHorizontalLayout({
			layoutOrder = self.props.layoutOrder,
			size = self.props.width and UDim2.new(0, self.props.width, 1, 0) or UDim2.fromScale(1, 1),
			onContainerSizeChange = self.onContainerSizeChange,
			horizontalAlignment = Enum.HorizontalAlignment.Left,
			padding = {
				left = 56,
				right = 24,
			},
		}, {
			ActionBarSection = hasActionBarProps and self:renderHorizontalLayout({
				layoutOrder = layoutConfig.layoutOrder.actionBarSection,
				size = layoutConfig.actionBarSectionSize,
				horizontalAlignment = Enum.HorizontalAlignment.Left,
			}, {
				ActionBar = Roact.createElement(ActionBar, {
					button = self.props.actionBarProps.button,
					buttonOverride = if v then self.props.actionBarProps.buttonOverride else nil,

					icons = self.props.actionBarProps.icons,
					marginOverride = layoutConfig.actionBarSectionMarginOverride,
					enableButtonAtStart = true,
				}),
			}) or nil,
			InfoSection = hasInfoProps and width ~= nil and self:renderHorizontalLayout({
				layoutOrder = layoutConfig.layoutOrder.infoSection,
				width = layoutConfig.infoSectionWidth,
				horizontalAlignment = layoutConfig.infoHorizontalAlignment,
				padding = layoutConfig.infoSectionPadding,
				internalSpacing = 12,
			}, {
				Icon = self.props.infoProps.icon and Roact.createElement(ImageSetLabel, {
					Size = UDim2.new(0, v2, 0, v2),
					LayoutOrder = 1,
					Position = UDim2.new(0, 0, 0, 0),
					Image = self.props.infoProps.icon,
					BackgroundTransparency = 1,
					ScaleType = Enum.ScaleType.Crop,
				}, {
					RoundCorner = Roact.createElement("UICorner", { CornerRadius = UDim.new(0, 8) }),
				}) or nil,
				Title = Roact.createElement(StyledTextLabel, {
					layoutOrder = 2,
					size = UDim2.new(0, 0, 0, 48),
					automaticSize = Enum.AutomaticSize.X,
					text = title,
					fluidSizing = false,
					textWrapped = true,
					textXAlignment = Enum.TextXAlignment.Left,
					colorStyle = p.Theme.TextEmphasis,
					fontStyle = header2,
					textTruncate = Enum.TextTruncate.AtEnd,
				}),
			}),
		})
	end)
end

function StickyActionBar:renderHorizontalLayout(data, p)
	return Roact.createElement("Frame", {
		Size = data.size and data.size or UDim2.new(0, data.width, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = data.layoutOrder,
		[Roact.Change.AbsoluteSize] = data.onContainerSizeChange,
	}, {
		Layout = Roact.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = data.horizontalAlignment,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, data.internalSpacing or 0),
		}),
		Padding = if data.padding
			then Roact.createElement("UIPadding", {
				PaddingLeft = UDim.new(0, data.padding.left or 0),
				PaddingRight = UDim.new(0, data.padding.right or 0),
				PaddingTop = UDim.new(0, data.padding.top or 0),
				PaddingBottom = UDim.new(0, data.padding.bottom or 0),
			})
			else nil,

		Elements = Roact.createFragment(p),
	})
end

return StickyActionBar