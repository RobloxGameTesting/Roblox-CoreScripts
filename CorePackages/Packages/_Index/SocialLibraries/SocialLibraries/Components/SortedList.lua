local SocialLibraries = script:FindFirstAncestor("SocialLibraries")
local dependencies = require(SocialLibraries.dependencies)

local Roact = dependencies.Roact

local SortedList = Roact.PureComponent:extend("SortedList")
SortedList.defaultProps = {
	entries = {},
	renderEntry = nil,
	entryHeight = 48,

	sortComparator = function(_, _): boolean
		return true
	end,
	LayoutOrder = 0,
}

function SortedList:sortEntries()
	local entries = {}

	for _, entry in pairs(self.props.entries) do
		table.insert(entries, entry)
	end

	table.sort(entries, self.props.sortComparator)

	return entries
end

function SortedList:render()
	local sortedEntries = self:sortEntries()

	local children = {
		layout = Roact.createElement("UIListLayout", {
			VerticalAlignment = Enum.VerticalAlignment.Top,
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
	}

	for layoutOrder, sortedEntry in pairs(sortedEntries) do
		local flag = layoutOrder == #sortedEntries

		table.insert(children, Roact.createElement("Frame", {
			Size = UDim2.new(1, 0, 0, self.props.entryHeight),
			BackgroundTransparency = 1,
			LayoutOrder = layoutOrder,
		}, {
			entry = self.props.renderEntry(sortedEntry, flag),
		}))
	end

	return Roact.createElement("Frame", {
		Size = UDim2.new(1, 0, 0, #self.props.entries * self.props.entryHeight),
		BackgroundTransparency = 1,
		LayoutOrder = self.props.LayoutOrder,
	}, children)
end

return SortedList