local Package = script.Parent.Parent
local Roact = require(Package.Roact)
local Cryo = require(Package.Cryo)
local t = require(Package.t)

local FocusContext = require(script.Parent.FocusContext)
local FocusNode = require(script.Parent.FocusNode)
local getEngineInterface = require(script.Parent.getEngineInterface)

local FocusControllerInternalApi = require(script.Parent.FocusControllerInternalApi)

local nones = {
	parentFocusNode = Cryo.None,
	parentNeighbors = Cryo.None,
	focusController = Cryo.None,

	onFocusGained = Cryo.None,
	onFocusLost = Cryo.None,
	onFocusChanged = Cryo.None,
	inputBindings = Cryo.None,

	innerRef = Cryo.None,
	restorePreviousChildFocus = Cryo.None,
	defaultChild = Cryo.None,
}

local v = {}

local function checkFocusManager(p)
	if p.focusController ~= nil and p.parentFocusNode ~= nil then
		return false, "Cannot attach a new focusController beneath an existing one"
	end

	return true
end

local validateProps = t.intersection(
	t.interface({
		parentFocusNode = t.optional(t.table),
		focusController = t.optional(t.table),
		innerRef = t.optional(t.table),

		restorePreviousChildFocus = t.boolean,
		inputBindings = t.table,
		defaultChild = t.optional(t.table),

		onFocusGained = t.optional(t.callback),
		onFocusLost = t.optional(t.callback),
		onFocusChanged = t.optional(t.callback),
	}),
	checkFocusManager
)

local defaultProps = {
	restorePreviousChildFocus = false,
	inputBindings = {},
}

local function asFocusable(p)
	local text = ("Focusable(%s)"):format(tostring(p))

	local extended = Roact.Component:extend(text)

	extended.validateProps = validateProps
	extended.defaultProps = defaultProps

	function extended:init()
		self.focused = false
		self.defaultRef = Roact.createRef()

		local parentNeighbors = self.props.parentNeighbors or v
		self:setState({
			focusNode = FocusNode.new(self.props, self:getRef()),
			parentNeighbors = parentNeighbors,
			neighbors = {
				NextSelectionLeft = self.props.NextSelectionLeft or parentNeighbors.NextSelectionLeft,
				NextSelectionRight = self.props.NextSelectionRight or parentNeighbors.NextSelectionRight,
				NextSelectionUp = self.props.NextSelectionUp or parentNeighbors.NextSelectionUp,
				NextSelectionDown = self.props.NextSelectionDown or parentNeighbors.NextSelectionDown,
			},
			needsDescendantAddedRefocusCounter = 0,
			needsDescendantRemovedRefocusCounter = 0,
		})

		function self.updateFocusedState(flag)
			if not self.focused and flag then
				self:gainFocus()
			elseif self.focused and not flag then
				self:loseFocus()
			end
		end

		if self:isRoot() then
			local flag = false

			function self.ancestryChanged(instance)
				if not flag and instance:IsDescendantOf(game) then
					flag = true
					self:getFocusControllerInternal():initialize(getEngineInterface(instance))
				end
			end

			function self.ancestryChangedListener(p)
				self.ancestryChanged(p)

				local fn = self.props[Roact.Event.AncestryChanged]
				if fn ~= nil then
					fn(p)
				end
			end

			function self.refreshFocusOnDescendantAdded(player)
				if self:getFocusControllerInternal():needsDescendantAddedRefocus() then
					self:setState(function(p)
						return {
							needsDescendantAddedRefocusCounter = p.needsDescendantAddedRefocusCounter + 1,
						}
					end)
				end

				local fn = self.props[Roact.Event.DescendantAdded]
				if fn ~= nil then
					fn(player)
				end
			end

			function self.refreshFocusOnDescendantRemoved(callback)
				if self:getFocusControllerInternal():needsDescendantRemovedRefocus() then
					self:setState(function(p)
						return {
							needsDescendantRemovedRefocusCounter = p.needsDescendantRemovedRefocusCounter + 1,
						}
					end)
				end

				local fn = self.props[Roact.Event.DescendantRemoving]
				if fn ~= nil then
					fn(callback)
				end
			end
		end
	end

	function extended.getDerivedStateFromProps(data, p)
		local neighbors = p.neighbors or v
		local parentNeighbors = data.parentNeighbors or v
		local nextSelectionLeft = data.NextSelectionLeft or parentNeighbors.NextSelectionLeft
		local nextSelectionRight = data.NextSelectionRight or parentNeighbors.NextSelectionRight
		local nextSelectionUp = data.NextSelectionUp or parentNeighbors.NextSelectionUp
		local nextSelectionDown = data.NextSelectionDown or parentNeighbors.NextSelectionDown

		if
			nextSelectionLeft ~= neighbors.NextSelectionLeft
			or nextSelectionRight ~= neighbors.NextSelectionRight
			or nextSelectionDown ~= neighbors.NextSelectionDown
			or nextSelectionUp ~= neighbors.NextSelectionUp
		then
			return {
				parentNeighbors = parentNeighbors,
				neighbors = {
					NextSelectionLeft = nextSelectionLeft,
					NextSelectionRight = nextSelectionRight,
					NextSelectionUp = nextSelectionUp,
					NextSelectionDown = nextSelectionDown,
				},
			}
		end

		return nil
	end

	function extended:gainFocus()
		self.focused = true

		if self.props.onFocusGained ~= nil then
			self.props.onFocusGained()
		end

		if self.props.onFocusChanged ~= nil then
			self.props.onFocusChanged(true)
		end
	end

	function extended:loseFocus()
		self.focused = false

		if self.props.onFocusLost ~= nil then
			self.props.onFocusLost()
		end

		if self.props.onFocusChanged ~= nil then
			self.props.onFocusChanged(false)
		end
	end

	function extended:isRoot(): boolean
		return self.props.focusController ~= nil and self.props.parentFocusNode == nil
	end

	function extended:getFocusControllerInternal()
		return self.state.focusNode.focusController[FocusControllerInternalApi]
	end

	function extended:getRef()
		return self.props.innerRef or self.defaultRef
	end

	function extended:render()
		local ref = self:getRef()
		local refs = {
			NextSelectionLeft = ref,
			NextSelectionRight = ref,
			NextSelectionDown = ref,
			NextSelectionUp = ref,
			[Roact.Ref] = ref,
		}

		local joined

		if self:isRoot() then
			local v2 = {
				[Roact.Event.AncestryChanged] = self.ancestryChangedListener,
				[Roact.Event.DescendantAdded] = self.refreshFocusOnDescendantAdded,
				[Roact.Event.DescendantRemoving] = self.refreshFocusOnDescendantRemoved,
			}

			joined = Cryo.Dictionary.join(refs, self.props, v2, nones)
		else
			joined = Cryo.Dictionary.join(
				refs,
				self.props.parentNeighbors or v,
				self.props,
				nones
			)
		end

		return Roact.createElement(FocusContext.Provider, { value = self.state }, Roact.createElement(p, joined))
	end

	function extended:didMount()
		self.state.focusNode:attachToTree(self.props.parentFocusNode, self.updateFocusedState)

		if self:isRoot() then
			self.ancestryChanged(self:getRef():getValue())
		end
	end

	function extended:didUpdate(_, p)
		self.state.focusNode:updateNavProps(self.props)

		local innerRef = self.props.innerRef or self.defaultRef
		if self.state.focusNode.ref ~= innerRef then
			error("Cannot change the ref passed to a Focusable component", 0)
		end

		if self.state.needsDescendantAddedRefocusCounter ~= p.needsDescendantAddedRefocusCounter then
			self:getFocusControllerInternal():descendantAddedRefocus()
		end

		if self.state.needsDescendantRemovedRefocusCounter ~= p.needsDescendantRemovedRefocusCounter then
			self:getFocusControllerInternal():descendantRemovedRefocus()
		end
	end

	function extended:willUnmount()
		self.state.focusNode:detachFromTree()

		if self:isRoot() then
			self:getFocusControllerInternal():teardown()
		end
	end

	return Roact.forwardRef(function(p2, innerRef)
		return Roact.createElement(FocusContext.Consumer, {
			render = function(p3)
				if p3 == nil and p2.focusController == nil then
					local joined = Cryo.Dictionary.join(p2, nones, { [Roact.Ref] = innerRef })
					return Roact.createElement(p, joined)
				end

				local joined = Cryo.Dictionary.join(p2, {
					parentFocusNode = p3 and p3.focusNode or nil,
					parentNeighbors = p3 and p3.neighbors or nil,
					innerRef = innerRef,
				})

				return Roact.createElement(extended, joined)
			end,
		})
	end)
end

return asFocusable