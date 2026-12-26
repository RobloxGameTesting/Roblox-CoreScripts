local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)

local View = Foundation.View
local useBreakpoint = Foundation.Hooks.useBreakpoint

local StatsCard = require(script.Parent.StatsCard.StatsCard)
local getStatsCardColumns = require(script.Parent.getStatsCardColumns)

local function StatsCardContainer(props)
	local state, ref = React.useState(nil)

	local _, v = useBreakpoint(state)
	local statsCardColumns = if v.X > 0 then getStatsCardColumns(v.X) else 2

	local cards = props.cards
	local children = {}
	for i = 1, math.ceil(#cards / statsCardColumns) do
		local children2 = {}
		for j = 1, statsCardColumns do
			local index = (i - 1) * statsCardColumns + j
			local card = cards[index]
			if card ~= nil then
				children2[`Cell{j}`] = React.createElement(View, {
					LayoutOrder = j,
					tag = "fill auto-y",
				}, {
					Card = React.createElement(StatsCard, card),
				})
			end
		end
		children[`Row{i}`] = React.createElement(View, {
			LayoutOrder = i,
			tag = "row gap-medium size-full-0 auto-y",
		}, children2)
	end

	return React.createElement(View, {
		LayoutOrder = props.layoutOrder,
		tag = "col gap-medium size-full-0 auto-y",
		testId = props.testId or "StatsCardContainer",
		ref = ref,
	}, children)
end

return StatsCardContainer