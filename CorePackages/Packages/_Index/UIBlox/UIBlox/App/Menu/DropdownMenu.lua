local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent

local Roact = require(parent4.Roact)
local t = require(parent4.t)
local Cryo = require(parent4.Cryo)

local Images = require(parent3.App.ImageSet.Images)
local ControlState = require(parent3.Core.Control.Enum.ControlState)

local DropdownMenuList = require(parent3.App.Menu.DropdownMenuList)
local DropdownMenuCell = require(parent3.App.Menu.DropdownMenuCell)
local validateColorInfo = require(parent3.Core.Style.Validator.validateColorInfo)

local bind = require(parent3.Utility.bind)
local useStyle = require(parent3.Core.Style.useStyle)
local StyleDefaults = require(script.Parent.StyleDefaults)

local function getCellDataKey(p) -- 2 equivalent calls inferred from this helper
	return if p.key ~= nil then p.key else p.text
end

local DropdownMenu = Roact.Component:extend("DropdownMenu")

DropdownMenu.validateProps = t.strictInterface({
	placeholder = t.string,

	onChange = t.callback,

	height = t.optional(t.UDim),

	screenSize = t.Vector2,

	showDropShadow = t.optional(t.boolean),

	fixedListHeight = t.optional(t.number),

	errorState = t.optional(t.boolean),

	isDisabled = t.optional(t.boolean),

	onMenuOpenChange = t.optional(t.callback),

	menuListBackground = t.optional(validateColorInfo),

	cellDatas = t.array(t.strictInterface({
		icon = t.optional(t.union(t.table, t.string)),

		text = t.string,

		key = t.optional(t.string),

		disabled = t.optional(t.boolean),

		keyCodeLabel = t.optional(t.union(
			t.enum(Enum.KeyCode),
			t.strictInterface({
				key = t.enum(Enum.KeyCode),
				axis = t.optional(t.string),
			})
		)),

		iconColorOverride = t.optional(t.Color3),

		textColorOverride = t.optional(t.Color3),
	})),

	menuStateColors = t.optional(t.strictInterface({
		buttonDefault = t.optional(validateColorInfo),

		contentDefault = t.optional(validateColorInfo),

		alert = t.optional(validateColorInfo),
	})),

	enableTokenOverride = t.optional(t.boolean),

	isForcedClosed = t.optional(t.boolean),

	selectionOrder = t.optional(t.number),

	dropdownMenuListPositionFixed = t.optional(t.boolean),

	defaultKey = t.optional(t.string),
})

DropdownMenu.defaultProps = {
	showDropShadow = false,
	fixedListHeight = nil,
	enableTokenOverride = false,
	dropdownMenuListPositionFixed = false,
	defaultKey = nil,
}

function DropdownMenu:didUpdate(_, p)
	if self.props.onMenuOpenChange and self.state.menuOpen ~= p.menuOpen then
		self.props.onMenuOpenChange(self.state.menuOpen)
	end
end

function DropdownMenu:init()
	self:setState({
		menuOpen = false,
		selectedKey = self.props.defaultKey,
		absoluteSize = Vector2.new(0, 0),
	})

	function self.openMenu()
		self:setState({ menuOpen = true })
	end

	function self.closeMenu()
		self:setState({ menuOpen = false })
	end

	function self.onSelect(selectedKey)
		self:setState({
			menuOpen = false,
			selectedKey = selectedKey,
		})
		self.props.onChange(selectedKey)
	end

	function self.mapCellData(p)
		local cellDataKey = getCellDataKey(p) -- inferred equivalent call
		local joined = Cryo.Dictionary.join(p, { key = Cryo.None })
		joined.onActivated = bind(self.onSelect, cellDataKey)
		joined.selected = self.state.selectedKey == cellDataKey
		return joined
	end

	function self.onResize(guiObject)
		self:setState({ absoluteSize = guiObject.AbsoluteSize })
	end
end

function DropdownMenu.getDerivedStateFromProps(props, p)
	local found = false
	for _, cellData in props.cellDatas do
		if getCellDataKey(cellData) == p.selectedKey then -- inferred equivalent call
			found = true
			break
		end
	end

	if not found then
		return { selectedKey = Roact.None }
	end

	return nil
end

function DropdownMenu:render()
	local cellDatas = self.props.cellDatas
	local mapped = Cryo.List.map(cellDatas, self.mapCellData)

	local selectionOrder = self.props.selectionOrder

	local result = Cryo.List.findWhere(mapped, function(p)
		return p.selected
	end)
	local text = if result ~= nil then mapped[result].text else self.props.placeholder

	local absoluteSize = self.state.absoluteSize
	local flag = absoluteSize.X > 640
	local buttonStateColorMap, contentStateColorMap

	if self.props.enableTokenOverride then
		local v = self.props.menuStateColors.buttonDefault
		local contentDefault = self.props.menuStateColors.contentDefault

		if self.props.errorState then
			v = self.props.menuStateColors.alert
		end

		buttonStateColorMap = { [ControlState.Default] = v }
		contentStateColorMap = { [ControlState.Default] = contentDefault }
	else
		local text2 = "SecondaryDefault"
		local v = "SecondaryOnHover"

		if self.state.menuOpen then
			v = text2
		end

		if self.props.errorState then
			text2 = "Alert"
			v = "Alert"
		end
		buttonStateColorMap = {
			[ControlState.Default] = text2,
			[ControlState.Hover] = v,
		}
		contentStateColorMap = { [ControlState.Default] = "TextEmphasis" }
	end

	if self.props.isForcedClosed and self.state.menuOpen then
		self:setState({ menuOpen = false })
	end

	return Roact.createElement("Frame", {
		Size = UDim2.new(UDim.new(1, 0), self.props.height),
		BackgroundTransparency = 1,
		[Roact.Change.AbsoluteSize] = self.onResize,
		[Roact.Ref] = self.props[Roact.Ref],
	}, {
		InnerFrame = Roact.createElement("Frame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
		}, {
			SpawnButton = Roact.createElement(DropdownMenuCell, {
				Size = UDim2.fromScale(1, 1),
				buttonImage = Images["component_assets/circle_17_stroke_1"],
				buttonStateColorMap = buttonStateColorMap,
				contentStateColorMap = contentStateColorMap,
				icon = self.state.menuOpen and Images["truncate_arrows/actions_truncationCollapse"]
					or Images["truncate_arrows/actions_truncationExpand"],
				text = text,
				isDisabled = self.props.isDisabled,
				isLoading = false,
				isActivated = self.state.menuOpen,
				hasContent = result ~= nil,
				userInteractionEnabled = true,
				onActivated = function()
					if self.state.menuOpen then
						self.closeMenu()
					else
						self.openMenu()
					end
				end,
				enableTokenOverride = self.props.enableTokenOverride,
				SelectionOrder = selectionOrder,
			}),
			DropdownMenuList = Roact.createElement(DropdownMenuList, {
				buttonProps = mapped,
				zIndex = 2,

				open = self.state.menuOpen,
				openPositionY = UDim.new(0, 12),
				buttonSize = UDim2.fromScale(1, 1),
				closeBackgroundVisible = false,

				menuListBackground = self.props.menuListBackground,
				screenSize = self.props.screenSize,
				showDropShadow = self.props.showDropShadow,
				fixedListHeight = self.props.fixedListHeight,
				onDismiss = self.closeMenu,
				enableTokenOverride = self.props.enableTokenOverride,
				selectionOrder = if selectionOrder then selectionOrder + 1 else nil,
				menuPositionFixed = self.props.dropdownMenuListPositionFixed,
			}),
			UISizeConstraint = flag
				and Roact.createElement("UISizeConstraint", {
					MaxSize = Vector2.new(300, math.huge),
				})
				or nil,
		}) or nil,
	})
end

return Roact.forwardRef(function(props, p)
	local v

	if props.enableTokenOverride then
		local style = useStyle()
		local dropdownMenuDefaultTokens = StyleDefaults.getDropdownMenuDefaultTokens(style)

		local joined = Cryo.Dictionary.join(dropdownMenuDefaultTokens.menuStateColors, props.menuStateColors or {})
		v = Cryo.Dictionary.join(props, {
			height = props.height or dropdownMenuDefaultTokens.height,
			menuStateColors = joined,
		})
	else
		v = props
	end

	return Roact.createElement(
		DropdownMenu,
		Cryo.Dictionary.join(v, { [Roact.Ref] = p })
	)
end)