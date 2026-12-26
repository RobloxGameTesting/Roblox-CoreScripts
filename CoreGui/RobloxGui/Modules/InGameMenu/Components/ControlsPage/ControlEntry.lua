local CorePackages = game:GetService("CorePackages")

local InGameMenuDependencies = require(CorePackages.Packages.InGameMenuDependencies)
local Roact = InGameMenuDependencies.Roact
local t = InGameMenuDependencies.t
local UIBlox = InGameMenuDependencies.UIBlox

local Package = script.Parent.Parent.Parent

local GlobalConfig = require(Package.GlobalConfig)

local ThemedTextLabel = require(Package.Components.ThemedTextLabel)
local KeyLabel = UIBlox.App.Menu.KeyLabel
local PointerLabel = require(Package.Components.PointerLabel)
local Divider = require(Package.Components.Divider)

local withLocalization = require(Package.Localization.withLocalization)

local strictInterface = t.strictInterface({
	actionDescription = t.string,
	inputs = t.table,
	isList = t.optional(t.boolean),
	hasDivider = t.boolean,
	LayoutOrder = t.integer,
})

local function renderHorizontalSpacer(text, layoutOrder, flag) -- 2 equivalent calls inferred from this helper
	local udim = flag and UDim2.new(0, 19, 0, 24) or UDim2.new(0, 19, 0, 16)
	local bottom = flag and Enum.TextYAlignment.Bottom

	return Roact.createElement(ThemedTextLabel, {
		themeKey = "TextEmphasis",
		fontKey = "Header1",
		Text = text,
		Size = udim,
		TextYAlignment = bottom,
		LayoutOrder = layoutOrder,
	})
end

local function renderKey(value, layoutOrder)
	if value.EnumType == Enum.KeyCode then
		return Roact.createElement(KeyLabel, {
			keyCode = value,
			textThemeKey = "TextEmphasis",
			LayoutOrder = layoutOrder,
		})
	end
	return Roact.createElement(PointerLabel, {
		input = value,
		LayoutOrder = layoutOrder,
	})
end

local function renderInputIconContainer(inputs, isList)
	local children = {}
	local offset = if not isList then 7 else 0
	children.ListLayout = Roact.createElement("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		HorizontalAlignment = Enum.HorizontalAlignment.Right,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, offset),
	})

	local count = 1
	for i, list in ipairs(inputs) do
		if typeof(list) ~= "table" then
			children["input" .. i] = renderKey(list, count)
			count += 1

			if isList and i == #inputs then
				children.Elipses = renderHorizontalSpacer("...", count, true)
			end
		else
			for j, item in ipairs(list) do
				local text = string.format("%d_%d", i, j)
				children["groupedInput" .. text] = renderKey(item, count)
				count += 1

				if j < #list then
					children["groupedDivider" .. text] = renderHorizontalSpacer("+", count) -- inferred equivalent call
					count += 1
				end
			end
		end

		if not isList and i < #inputs then
			children["divider" .. i] = renderHorizontalSpacer("/", count) -- inferred equivalent call
			count += 1
		end
	end

	return Roact.createElement("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(0, 0, 1, 0),
		Position = UDim2.new(1, 0, 0, 0),
	}, children)
end

local function ControlEntry(props)
	if GlobalConfig.propValidation then
		assert(strictInterface(props))
	end

	return withLocalization({ actionDescription = props.actionDescription })(function(p)
		return Roact.createElement("Frame", {
			LayoutOrder = props.LayoutOrder,
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, 50),
		}, {
			ActionLabel = Roact.createElement(ThemedTextLabel, {
				fontKey = "Header2",
				themeKey = "TextEmphasis",

				TextXAlignment = Enum.TextXAlignment.Left,
				Size = UDim2.new(0, 200, 0, 22),
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.new(0, 0, 0.5, 0),

				Text = p.actionDescription,
			}),
			Divider = props.hasDivider and Roact.createElement(Divider, {
				Size = UDim2.new(1, 0, 0, 1),
				Position = UDim2.new(0, 0, 1, -1),
			}),
			Inputs = renderInputIconContainer(props.inputs, props.isList),
		})
	end)
end

return ControlEntry