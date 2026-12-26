local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent

local Roact = require(parent4.Roact)
local Cryo = require(parent4.Cryo)

local Interactable = require(parent3.Core.Control.Interactable)

local SelectionMode = require(script.Parent.Enum.SelectionMode)

local InteractableListItem = Roact.PureComponent:extend("InteractableListItem")

function InteractableListItem:init()
	function self.onStateChanged(_, p)
		self.props.setInteractableState(self.props.id, p)
	end
	function self.onActivated()
		local selection = self.props.selection
		local filtered = { self.props.id }
		if self.props.selectionMode == SelectionMode.Multiple then
			filtered = Cryo.List.filter(selection, function(id)
				return id ~= self.props.id
			end)
			if #filtered == #selection then
				table.insert(filtered, self.props.id)
			end
		end
		if self.props.onSelectionChanged then
			self.props.onSelectionChanged(filtered, selection)
		end
		if self.props.selectionMode ~= SelectionMode.None then
			self.props.setSelection(filtered)
		end
	end
end

function InteractableListItem:render()
	local flag = Cryo.List.find(self.props.selection, self.props.id) ~= nil

	local children, v = self.props.renderItem(self.props.item, self.props.interactableState, flag, self.props.id)

	return Roact.createElement(
		Interactable,
		Cryo.Dictionary.join(
			{
				Size = self.props.itemSize,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
			},
			v or {},
			{
				onStateChanged = self.onStateChanged,
				[Roact.Event.Activated] = self.onActivated,
			}
		),
		children
	)
end

return InteractableListItem