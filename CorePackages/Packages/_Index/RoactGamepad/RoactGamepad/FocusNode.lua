local parent = script.Parent.Parent
local Cryo = require(parent.Cryo)

local FocusControllerInternalApi = require(script.Parent.FocusControllerInternalApi)
local inputBindingsEqual = require(script.Parent.inputBindingsEqual)
local debugPrint = require(script.Parent.debugPrint)
local Config = require(script.Parent.Config)

local FocusNode = {}
FocusNode.__index = FocusNode

function FocusNode.new(data, ref)
	local focusController
	if data.parentFocusNode ~= nil then
		focusController = data.parentFocusNode.focusController
	elseif data.focusController ~= nil then
		focusController = data.focusController
	else
		error("Cannot create node without focus manager")
	end

	local self = setmetatable({
		focusController = focusController,
		ref = ref,
		lastFocused = nil,
	}, FocusNode)

	self:updateNavProps(data)

	return self
end

function FocusNode:__getFocusControllerInternal()
	return self.focusController[FocusControllerInternalApi]
end

function FocusNode:__findDefaultChildNode()
	local minLayoutOrder = math.huge
	local foundChild

	local result = self:__getFocusControllerInternal()
	local children = result:getChildren(self)
	local value = self.ref:getValue()

	for k, child in pairs(children) do
		local value2 = k:getValue()

		while value2 ~= value and value2 ~= nil do
			if value2:isA("GuiObject") then
				local layoutOrder = value2.LayoutOrder

				if layoutOrder ~= 0 then
					if not (layoutOrder < minLayoutOrder) then
						break
					end
					minLayoutOrder = layoutOrder
					foundChild = child
					break
				end
			end

			value2 = value2.Parent
		end
	end

	if foundChild ~= nil then
		return foundChild
	end

	for k, child in pairs(children) do
		if k:getValue() ~= nil then
			return child
		end
	end

	return nil
end

function FocusNode:updateNavProps(data)
	local restorePreviousChildFocus = false
	if data.restorePreviousChildFocus ~= nil then
		restorePreviousChildFocus = data.restorePreviousChildFocus
	end

	local inputBindings = self.inputBindings

	self.defaultChildRef = data.defaultChild
	self.restorePreviousChildFocus = restorePreviousChildFocus
	self.inputBindings = data.inputBindings or {}

	local result = self:__getFocusControllerInternal()
	if result:isNodeFocused(self) and not inputBindingsEqual(inputBindings, self.inputBindings) then
		result:updateInputBindings()
	end
end

function FocusNode:focus()
	if not Config.Enabled then
		return
	end

	local result = self:__getFocusControllerInternal()
	if not result:isInitialized() then
		return
	end

	result:setInProgressFocus(self)
	local children = result:getChildren(self)
	if Cryo.isEmpty(children) then
		result:setSelection(self.ref:getValue())
	else
		local now = os.clock()
		local hasValue = self.defaultChildRef ~= nil
			and result.allNodes[self.defaultChildRef] ~= nil
			and self.defaultChildRef:getValue() ~= nil
		local flag = self.timeout == nil or now < self.timeout

		if self.restorePreviousChildFocus and self.lastFocused ~= nil and self.lastFocused:getValue() then
			debugPrint("[FOCUS] Restore previous focus:", self.lastFocused)
			result:moveFocusTo(self.lastFocused)
		elseif self.defaultChildRef and (flag or hasValue) then
			if hasValue then
				debugPrint("[FOCUS] Found valid default child", self.defaultChildRef, "for", self.ref)
				self.timeout = nil
				result:moveFocusTo(self.defaultChildRef)
			else
				if self.timeout == nil then
					debugPrint("[FOCUS] Default child specified is not valid. Wait for it to be assigned...")
					self.timeout = now + 0.5
				end
				task.delay(0, function()
					if result:isInProgressFocus(self) then
						self:focus()
					end
				end)
			end
		else
			if self.timeout ~= nil then
				debugPrint("[FOCUS] Timeout for default child of", self.ref)
				self.timeout = nil
			end
			local result2 = self:__findDefaultChildNode()
			if result2 ~= nil then
				debugPrint("[FOCUS] No default, use fallback logic to focus", result2.ref)
				result2:focus()
			else
				result:setFocusedLeaf(self)
				result:setInProgressFocus(nil)
			end
		end
	end
end

function FocusNode:attachToTree(parent, callback)
	local result = self:__getFocusControllerInternal()
	result:registerNode(parent, self.ref, self)

	self.parent = parent
	self.disconnectSelectionListener = result:subscribeToSelectionChange(function()
		local nodeFocused = result:isNodeFocused(self)
		callback(nodeFocused)

		if self.parent ~= nil and nodeFocused then
			self.parent.lastFocused = self.ref
		end

		local children = result:getChildren(self)
		if not Cryo.isEmpty(children) and nodeFocused and result:getSelection() == self.ref:getValue() then
			self:focus()
		end
	end)
end

function FocusNode:detachFromTree()
	local result = self:__getFocusControllerInternal()
	result:deregisterNode(self.parent, self.ref)

	if self.disconnectSelectionListener ~= nil then
		self.disconnectSelectionListener()
		self.disconnectSelectionListener = nil
	end
end

return FocusNode