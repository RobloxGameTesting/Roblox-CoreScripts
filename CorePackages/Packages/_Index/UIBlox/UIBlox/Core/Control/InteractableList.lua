local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent

local Roact = require(parent4.Roact)
local t = require(parent4.t)
local Cryo = require(parent4.Cryo)

local bindingValidator = require(parent3.Core.Utility.bindingValidator)
local ControlState = require(parent3.Core.Control.Enum.ControlState)

local InteractableListItem = require(script.Parent.InteractableListItem)
local SelectionMode = require(script.Parent.Enum.SelectionMode)

local InteractableList = Roact.PureComponent:extend("InteractableList")

InteractableList.validateProps = t.strictInterface({
	itemList = t.table,

	renderItem = t.callback,

	renderList = t.optional(t.callback),

	selection = t.optional(t.table),

	selectionMode = t.optional(SelectionMode.isEnumValue),

	onSelectionChanged = t.optional(t.callback),

	size = t.optional(t.UDim2),
	position = t.optional(t.UDim2),
	layoutOrder = t.optional(t.integer),
	padding = t.optional(t.UDim),
	fillDirection = t.optional(t.enum(Enum.FillDirection)),
	horizontalAlignment = t.optional(t.enum(Enum.HorizontalAlignment)),
	verticalAlignment = t.optional(t.enum(Enum.VerticalAlignment)),
	sortOrder = t.optional(t.enum(Enum.SortOrder)),
	automaticSize = t.optional(t.enum(Enum.AutomaticSize)),

	itemSize = t.optional(t.union(t.UDim2, bindingValidator(t.UDim2))),
})

InteractableList.defaultProps = {
	renderList = function(items, callback, data)
		local list = {
			Roact.createElement("UIListLayout", {
				Padding = data.padding,
				FillDirection = data.fillDirection,
				HorizontalAlignment = data.horizontalAlignment,
				VerticalAlignment = data.verticalAlignment,
				SortOrder = data.sortOrder,
				key = "$layout",
			}),
		}

		for k in pairs(items) do
			table.insert(list, callback(k))
		end
		return Roact.createElement("Frame", {
			Size = data.size,
			Position = data.position,
			BackgroundTransparency = 1,
			AutomaticSize = data.automaticSize,
			BorderSizePixel = 0,
		}, list)
	end,
	size = UDim2.fromScale(1, 1),
	itemSize = UDim2.fromScale(1, 1),
	selectionMode = SelectionMode.Single,
}

function InteractableList:init()
	local state = {
		interactable = {},
		selection = {},
	}
	if self.props.selectionMode == SelectionMode.Single then
		local key = next(self.props.itemList)
		if key ~= nil then
			state.selection = { key }
		end
	end
	self:setState(state)

	function self.setInteractableState(key, interactableState)
		self:setState(function(p)
			return {
				interactable = Cryo.Dictionary.join(p.interactable, { [key] = interactableState }),
			}
		end)
	end
	function self.setSelection(selection)
		self:setState({ selection = selection })
	end
end

function InteractableList:getSelection()
	if self.props.selection then
		return self.props.selection
	end
	if self.props.selectionMode == SelectionMode.None then
		return {}
	end
	local filtered = Cryo.List.filter(self.state.selection, function(key)
		return self.props.itemList[key] ~= nil
	end)
	if self.props.selectionMode == SelectionMode.Single then
		local v = filtered[#filtered]
		if v == nil then
			v = next(self.props.itemList)
		end
		if v ~= nil then
			return { v }
		end
		return {}
	end

	return filtered
end

function InteractableList:didMount()
	if self.props.selection == nil and self.props.onSelectionChanged then
		self.props.onSelectionChanged(self:getSelection())
	end
end

function InteractableList:render()
	return self.props.renderList(self.props.itemList, function(id)
		local default = self.state.interactable[id] or ControlState.Default
		local selection = self:getSelection()

		return Roact.createElement(InteractableListItem, {
			id = id,
			item = self.props.itemList[id],
			interactableState = default,
			selection = selection,
			renderItem = self.props.renderItem,
			itemSize = self.props.itemList[id] and self.props.itemList[id].itemSize or self.props.itemSize,
			selectionMode = self.props.selectionMode,
			onSelectionChanged = self.props.onSelectionChanged,
			setInteractableState = self.setInteractableState,
			setSelection = self.setSelection,
			key = tostring(id),
		})
	end, self.props)
end

return InteractableList