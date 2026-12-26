local AppBlox = script:FindFirstAncestor("AppBlox")
local parent = AppBlox.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local useBreakpoint = require(parent.Foundation).Hooks.useBreakpoint
local useResponsive = require(parent.Foundation).Hooks.useResponsive
local ResponsiveProvider = require(parent.Foundation).ResponsiveProvider
local Cryo = require(parent.Cryo)

local SharedFlags = require(parent.SharedFlags)

local defineFastFlag = game:DefineFastFlag("LuaAppInfoTableResponsiveProviderOverride", false)
local FFlagInfoTableStableItemKeys = SharedFlags.FFlagInfoTableStableItemKeys

local Breakpoint = Foundation.Enums.Breakpoint

local function buildColumnMajorChildren(list, numColumns: number, size: number)
	local len = #list
	local count = math.ceil(len / numColumns)
	local children = {}
	local layoutOrder = 0
	for i = 1, count do
		for j = 1, numColumns do
			layoutOrder += 1
			local sum = (j - 1) * count + i

			local children2
			if sum <= len then
				children2 = list[sum]
			else
				children2 = React.createElement(Foundation.View, {
					tag = "size-full-0 auto-y",
					BackgroundTransparency = 1,
				})
			end

			local text
			if FFlagInfoTableStableItemKeys then
				text = if sum <= len then `Cell_{sum}` else `Placeholder_{layoutOrder}`
			else
				text = `Cell_{layoutOrder}`
			end
			children[text] = React.createElement(Foundation.Grid.Cell, {
				size = size,
				tag = "size-full-0 auto-y",
				LayoutOrder = layoutOrder,
			}, children2)
		end
	end
	return children
end

local function InfoTable(props)
	local numColumns = if props.numColumns and props.numColumns > 0 then props.numColumns else 1
	local state, setState
	local state2, setState2
	if defineFastFlag then
		state, setState = React.useState(false)
		state2, setState2 = React.useState(nil)
	end

	local columnMajorChildren = {}
	local size = 12 / numColumns
	if not defineFastFlag or state then
		if numColumns > 1 then
			columnMajorChildren = buildColumnMajorChildren(props.items, numColumns, size)
		else
			for layoutOrder, children in props.items do
				columnMajorChildren[`Cell_{layoutOrder}`] = React.createElement(Foundation.Grid.Cell, {
					size = size,
					tag = "size-full-0 auto-y",
					LayoutOrder = layoutOrder,
				}, children)
			end
		end
	end

	local joined
	if defineFastFlag then
		local responsive = useResponsive()
		joined = Cryo.Dictionary.join(responsive.config, {
			grid = Cryo.Dictionary.join(responsive.config.grid, {
				margins = {
					[Breakpoint.XSmall] = 0,
					[Breakpoint.Small] = 0,
					[Breakpoint.Medium] = 0,
					[Breakpoint.Large] = 0,
					[Breakpoint.XLarge] = 0,
					[Breakpoint.XXLarge] = 0,
				},
			}),
		})
	end

	if defineFastFlag then
		local _, v = useBreakpoint(state2)

		React.useEffect(function()
			if v.X > 0 then
				task.defer(function()
					setState(true)
				end)
			end
		end, { v.X })

		return React.createElement("Frame", {
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			LayoutOrder = props.LayoutOrder,
			ref = setState2,
		}, {
			ContentFrame = React.createElement("Frame", {
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
				LayoutOrder = props.LayoutOrder,
			}, {
				Grid = React.createElement(
					ResponsiveProvider,
					{ config = joined },
					React.createElement(Foundation.Grid.Root, {
						tag = props.gridTag,
						testId = props.testId,
					}, columnMajorChildren)
				),
			}),
		})
	end

	if defineFastFlag then
		return React.createElement(
			ResponsiveProvider,
			{ config = joined },
			React.createElement(Foundation.Grid.Root, {
				tag = props.gridTag,
				LayoutOrder = props.LayoutOrder,
				testId = props.testId,
			}, columnMajorChildren)
		)
	end

	return React.createElement(Foundation.Grid.Root, {
		tag = props.gridTag,
		LayoutOrder = props.LayoutOrder,
		testId = props.testId,
	}, columnMajorChildren)
end

return React.memo(InfoTable)