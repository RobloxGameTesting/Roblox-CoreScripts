local parent = script.Parent.Parent
local Cryo = require(parent.Cryo)

local Input = require(script.Parent.Input)
local createSignal = require(script.Parent.createSignal)
local debugPrint = require(script.Parent.debugPrint)

local FocusControllerInternalApi = require(script.Parent.FocusControllerInternalApi)

local FocusController = {}
FocusController.__index = FocusController

function FocusController.new()
	return setmetatable({
		selectionChangedSignal = createSignal(),
		boundInputsChangedSignal = createSignal(),

		focusNodeTree = {},
		allNodes = {},
		rootRef = nil,
		engineInterface = nil,
		captureFocusOnInitialize = false,
		moveFocusToOnInitialize = nil,

		inputDisconnectors = {},
		boundInputs = {},
		focusedLeaf = nil,
		inProgressFocus = nil,
	}, FocusController)
end

function FocusController:isInitialized(): boolean
	return self.engineInterface ~= nil
end

function FocusController:moveFocusTo(moveFocusToOnInitialize)
	if self.engineInterface == nil then
		self.moveFocusToOnInitialize = moveFocusToOnInitialize
		return
	end

	debugPrint("[FOCUS] Move focus to", moveFocusToOnInitialize)
	local allNode = self.allNodes[moveFocusToOnInitialize]

	if allNode ~= nil and not self:isNodeFocused(allNode) then
		allNode:focus()
	end
	self:debugPrintTree()
end

function FocusController:moveFocusToNeighbor(key)
	if self.engineInterface == nil then
		error("FocusController is not connected to a component hierarchy!", 2)
	end

	if self.focusedLeaf ~= nil then
		debugPrint("[FOCUS] Move focus to", key, "from", self.focusedLeaf.ref)
		local value = self.focusedLeaf.ref:getValue()
		if value ~= nil and value[key] ~= nil then
			self:setSelection(value[key])
		end
	end
end

function FocusController:getSelection()
	return self.engineInterface.getSelection()
end

function FocusController:setSelection(selection)
	self.engineInterface.setSelection(selection)
end

function FocusController:registerNode(key, rootRef, p)
	if key ~= nil then
		debugPrint("[TREE ] Registering child node", rootRef)

		local v = self.focusNodeTree[key] or {}
		v[rootRef] = p
		self.focusNodeTree[key] = v
		self.allNodes[rootRef] = p

		self:descendantAddedRefocus()
	else
		debugPrint("[TREE ] Registering root node", rootRef)
		self.rootRef = rootRef
		self.allNodes[rootRef] = p

		if self.captureFocusOnRootRegistered then
			self.captureFocusOnRootRegistered = false
			self:captureFocus()
		end
	end
end

function FocusController:deregisterNode(key, key2)
	if key ~= nil then
		debugPrint("[TREE ] Deregistering child node", key2)
		self.focusNodeTree[key][key2] = nil
		self.allNodes[key2] = nil

		self:descendantRemovedRefocus()
	else
		debugPrint("[TREE ] Deregistering root node", key2)
		self.allNodes[key2] = nil
	end
end

function FocusController:needsDescendantRemovedRefocus()
	if self.focusedLeaf == nil then
		return
	end

	return self.focusedLeaf.ref:getValue() == nil
end

function FocusController:descendantRemovedRefocus()
	if self:needsDescendantRemovedRefocus() then
		debugPrint("[FOCUS] Focused node was removed; refocusing from nearest existing ancestor")

		local parent = self.focusedLeaf.parent
		while parent ~= nil and self.allNodes[parent.ref] == nil do
			parent = parent.parent
		end

		if parent ~= nil then
			parent:focus()
		end
	end
end

function FocusController:needsDescendantAddedRefocus(): boolean?
	if self.focusedLeaf == nil then
		return nil
	end

	return not Cryo.isEmpty(self:getChildren(self.focusedLeaf))
end

function FocusController:descendantAddedRefocus()
	if self:needsDescendantAddedRefocus() then
		debugPrint("[FOCUS] Currently-focused node is no longer a leaf; refocusing", self.focusedLeaf.ref)
		self.focusedLeaf:focus()
	end
end

function FocusController:getChildren(key)
	return self.focusNodeTree[key] or {}
end

function FocusController:isNodeFocused(allNode): boolean
	if self.focusedLeaf == nil then
		return false
	end

	if self.focusedLeaf == allNode then
		return true
	end

	local parent = self.focusedLeaf.parent
	while parent ~= nil do
		if parent == allNode then
			return true
		end

		parent = parent.parent
	end

	return false
end

function FocusController:setFocusedLeaf(focusedLeaf)
	self.focusedLeaf = focusedLeaf
end

function FocusController:setInProgressFocus(inProgressFocus)
	self.inProgressFocus = inProgressFocus
end

function FocusController:isInProgressFocus(inProgressFocus): boolean
	return self.inProgressFocus == inProgressFocus
end

function FocusController:debugPrintTree()
	if not debugPrint.isEnabled then
		return
	end

	local function recursePrintTree(allNode, p)
		local ref = tostring(allNode.ref)
		if self:isNodeFocused(allNode) then
			ref ..= "*"
		end

		debugPrint(p, ref)

		local children = self:getChildren(allNode)
		for _, child in pairs(children) do
			recursePrintTree(child, p .. "  ")
		end
	end

	debugPrint("Focus Node Tree:")
	local allNode = self.allNodes[self.rootRef]
	recursePrintTree(allNode, "  ")
end

function FocusController:updateInputBindings()
	local inputBindingsByUniqueKey = {}

	local focusedLeaf = self.focusedLeaf
	while focusedLeaf ~= nil do
		for _, inputBinding in pairs(focusedLeaf.inputBindings) do
			local uniqueKey = Input.getUniqueKey(inputBinding)
			local inputBinding2 = inputBindingsByUniqueKey[uniqueKey]
			if inputBinding2 == nil then
				debugPrint("[INPUT] Bind input", uniqueKey)
				inputBindingsByUniqueKey[uniqueKey] = inputBinding
			end
		end

		focusedLeaf = focusedLeaf.parent
	end

	for _, inputDisconnector in pairs(self.inputDisconnectors) do
		inputDisconnector()
	end

	self.inputDisconnectors = {}
	self.boundInputs = {}
	for k, inputBinding in pairs(inputBindingsByUniqueKey) do
		self.inputDisconnectors[k] = Input.connectToEvent(inputBinding, self.engineInterface)
		if inputBinding.keyCode then
			self.boundInputs[inputBinding.keyCode] = inputBinding.meta or {}
		end
	end
	self.boundInputsChangedSignal:fire(self.boundInputs)
end

function FocusController:initialize(engineInterface)
	if self.engineInterface ~= nil then
		error(
			"FocusController cannot be initialized more than once; make sure you are not passing it to multiple components"
		)
	end

	self.engineInterface = engineInterface

	self.guiServiceConnection = engineInterface.subscribeToSelectionChanged(function()
		if self.rootRef == nil then
			return
		end

		local hasFocusedLeaf = self.focusedLeaf ~= nil

		self.focusedLeaf = nil
		local selection = engineInterface.getSelection()
		local value = self.rootRef:getValue()

		if selection ~= nil and (value == selection or selection:IsDescendantOf(value)) then
			debugPrint(
				"[EVENT] Selection changed to",
				selection,
				"in focus hierarchy beginning at",
				value
			)

			for k, focusedLeaf in pairs(self.allNodes) do
				if selection == k:getValue() then
					self.focusedLeaf = focusedLeaf
					break
				end
			end
		end

		if self.focusedLeaf ~= nil or hasFocusedLeaf then
			self.selectionChangedSignal:fire()

			self:updateInputBindings()
		end
	end)

	if self.captureFocusOnInitialize then
		self:captureFocus()
	end

	if self.moveFocusToOnInitialize then
		self:moveFocusTo(self.moveFocusToOnInitialize)
	end
end

function FocusController:captureFocus()
	if self.engineInterface == nil then
		self.captureFocusOnInitialize = true
	elseif self.rootRef == nil then
		self.captureFocusOnRootRegistered = true
	else
		self.allNodes[self.rootRef]:focus()
		self:debugPrintTree()
	end
end

function FocusController:releaseFocus()
	if self.engineInterface ~= nil then
		self.engineInterface.setSelection(nil)
	end
	self.captureFocusOnInitialize = false
	self.captureFocusOnRootRegistered = false
end

function FocusController:teardown()
	if self.guiServiceConnection ~= nil then
		self.guiServiceConnection:Disconnect()
	end

	for _, inputDisconnector in pairs(self.inputDisconnectors) do
		inputDisconnector()
	end

	self.rootRef = nil
	self.engineInterface = nil
	self.captureFocusOnInitialize = false
	self.captureFocusOnRootRegistered = false
	self.focusedLeaf = nil
end

function FocusController:subscribeToSelectionChange(p)
	debugPrint("[TREE ] New subscription to selection change event")
	return self.selectionChangedSignal:subscribe(p)
end

function FocusController.createPublicApiWrapper()
	local focusController = FocusController.new()

	return {
		[FocusControllerInternalApi] = focusController,
		moveFocusTo = function(...)
			focusController:moveFocusTo(...)
		end,
		moveFocusLeft = function()
			focusController:moveFocusToNeighbor("NextSelectionLeft")
		end,
		moveFocusRight = function()
			focusController:moveFocusToNeighbor("NextSelectionRight")
		end,
		moveFocusUp = function()
			focusController:moveFocusToNeighbor("NextSelectionUp")
		end,
		moveFocusDown = function()
			focusController:moveFocusToNeighbor("NextSelectionDown")
		end,
		captureFocus = function()
			focusController:captureFocus()
		end,
		releaseFocus = function()
			focusController:releaseFocus()
		end,
		getCurrentFocus = function()
			local focusedLeaf = focusController.focusedLeaf
			return focusedLeaf and focusedLeaf.ref or nil
		end,
		getBoundInputs = function()
			return focusController.boundInputs
		end,
		subscribeToBoundInputsChanged = function(p)
			return focusController.boundInputsChangedSignal:subscribe(p)
		end,
	}
end

return FocusController