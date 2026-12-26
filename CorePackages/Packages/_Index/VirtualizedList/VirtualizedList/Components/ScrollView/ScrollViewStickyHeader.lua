-- 10 of 10 functions are the same as in VirtualizedList 1.6.3 (jsdotlua/virtualized-list-lua, MIT) and take their names from there

local srcWorkspace = script.Parent.Parent.Parent
local Packages = srcWorkspace.Parent
local LuauPolyfill = require(Packages.LuauPolyfill)
local Boolean = LuauPolyfill.Boolean
local clearTimeout = LuauPolyfill.clearTimeout
local setTimeout = LuauPolyfill.setTimeout

local AnimatedAddition = {
	new = function(...)
		return nil
	end,
}

local AnimatedDiffClamp = {
	new = function(...)
		return nil
	end,
}

local React = require(Packages.React)

local StyleSheet = require(srcWorkspace.StyleSheet.StyleSheet)

local Platform = { OS = "roblox" }

local styles

local ScrollViewStickyHeader = React.Component:extend("ScrollViewStickyHeader")
function ScrollViewStickyHeader:init(props)
	warn("ScrollViewStickyHeader not fully implemented")
	self.props = props
	self.state = {
		measured = false,
		layoutY = 0,
		layoutHeight = 0,
		nextHeaderLayoutY = self.props.nextHeaderLayoutY,
		translateY = nil,
	}

	self._translateY = nil
	self._shouldRecreateTranslateY = true
	self._haveReceivedInitialZeroTranslateY = true

	self._debounceTimeout = 64

	function self.setNextHeaderY(_self, y: number)
		self._shouldRecreateTranslateY = true
		self.setState({ nextHeaderLayoutY = y })
	end

	function self._onLayout(_self, event)
		local layoutY = event.nativeEvent.layout.y
		local layoutHeight = event.nativeEvent.layout.height

		if layoutY ~= self.state.layoutY or layoutHeight ~= self.state.layoutHeight or self.state.measured ~= true then
			self._shouldRecreateTranslateY = true
		end
		self:setState({ measured = true, layoutY = layoutY, layoutHeight = layoutHeight })
		self.props:onLayout(event)
		local child = React.Children.only(self.props.children)
		if child.props.onLayout then
			child.props:onLayout(event)
		end
	end

	function self._setComponentRef(_, ref)
		self._ref = ref
	end
end

function ScrollViewStickyHeader:componentWillUnmount()
	if self._translateY ~= nil and self._animatedValueListenerId ~= nil then
		self._translateY:removeListener(self._animatedValueListenerId)
	end
	if Boolean.toJSBoolean(self._timer) then
		clearTimeout(self._timer)
	end
end

function ScrollViewStickyHeader:UNSAFE_componentWillReceiveProps(nextProps)
	if
		nextProps.scrollViewHeight ~= self.props.scrollViewHeight
		or nextProps.scrollAnimatedValue ~= self.props.scrollAnimatedValue
		or nextProps.inverted ~= self.props.inverted
	then
		self._shouldRecreateTranslateY = true
	end
end

function ScrollViewStickyHeader:updateTranslateListener(translateY, isFabric: boolean, offset)
	if self._translateY ~= nil and self._animatedValueListenerId ~= nil then
		self._translateY:removeListener(self._animatedValueListenerId)
	end
	self.translateY = if Boolean.toJSBoolean(offset) then AnimatedAddition.new(translateY, offset) else translateY

	self._shouldRecreateTranslateY = false

	if not isFabric then
		return
	end

	if not self._animatedValueListener then
		function self._animatedValueListener(ref)
			local value = ref.value

			if value == 0 and not self._haveReceivedInitialZeroTranslateY then
				self._haveReceivedInitialZeroTranslateY = true
				return
			end
			if Boolean.toJSBoolean(self._timer) then
				clearTimeout(self._timer)
			end
			self._timer = setTimeout(function()
				if value ~= self.state.translateY then
					self:setState({ translateY = value })
				end
			end, self._debounceTimeout)
		end
	end

	if self.state.translateY ~= 0 and self.state.translateY ~= nil then
		self._haveReceivedInitialZeroTranslateY = false
	end
	self._animatedValueListenerId = translateY:addListener(self._animatedValueListener)
end

function ScrollViewStickyHeader:render()
	local isFabric = self._ref
		and self._ref._internalInstanceHandle
		and self._ref._internalInstanceHandle.stateNode
		and Boolean.toJSBoolean(self._ref._internalInstanceHandle.stateNode.canonical)

	if self._shouldRecreateTranslateY then
		local inverted = self.props.inverted
		local scrollViewHeight = self.props.scrollViewHeight

		local measured = self.state.measured
		local layoutHeight = self.state.layoutHeight
		local layoutY = self.state.layoutY
		local nextHeaderLayoutY = self.state.nextHeaderLayoutY
		local inputRange = { -1, 0 }
		local outputRange = { 0, 0 }
		if measured then
			if inverted then
				if scrollViewHeight ~= nil then
					local stickStartPoint = layoutY + layoutHeight - scrollViewHeight
					if stickStartPoint > 0 then
						table.insert(inputRange, stickStartPoint)
						table.insert(outputRange, 0)
						table.insert(inputRange, stickStartPoint + 1)
						table.insert(outputRange, 1)

						local collisionPoint = (nextHeaderLayoutY or 0) - layoutHeight - scrollViewHeight
						if stickStartPoint < collisionPoint then
							table.insert(inputRange, collisionPoint)
							table.insert(inputRange, collisionPoint + 1)
							table.insert(outputRange, collisionPoint - stickStartPoint)
							table.insert(outputRange, collisionPoint - stickStartPoint)
						end
					end
				end
			else
				table.insert(inputRange, layoutY)
				table.insert(outputRange, 0)

				local collisionPoint = (nextHeaderLayoutY or 0) - layoutHeight
				if layoutY <= collisionPoint then
					table.insert(inputRange, collisionPoint)
					table.insert(inputRange, collisionPoint + 1)
					table.insert(outputRange, collisionPoint - layoutY)
					table.insert(outputRange, collisionPoint - layoutY)
				else
					table.insert(inputRange, layoutY + 1)
					table.insert(outputRange, 1)
				end
			end
		end

		self:updateTranslateListener(
			self.props.scrollAnimatedValue:interpolate({ inputRange = inputRange, outputRange = outputRange }),
			isFabric,
			if self.props.hiddenOnScroll then AnimatedDiffClamp.new(
				self.props.scrollAnimatedValue:interpolate({
					extrapolateLeft = "clamp",
					inputRange = { layoutY, layoutY + 1 },
					outputRange = { 0, 1 },
				}):interpolate({ inputRange = { 0, 1 }, outputRange = { 0, -1 } }),
				-self.state.layoutHeight,
				0
			) else nil
		)
	end

	local child = React.Children.only(self.props.children)

	local passthroughAnimatedPropExplicitValues
	if isFabric and self.state.translateY ~= nil then
		passthroughAnimatedPropExplicitValues = {
			style = { transform = { { translateY = self.state.translateY } } },
		}
	end

	return React.createElement(
		"AnimatedView",
		{
			collapsable = false,
			nativeID = self.props.nativeID,
			onLayout = self._onLayout,
			ref = self._setComponentRef,
			style = {
				child.props.style,
				styles.header,
				{
					transform = {
						{ translateY = self._translateY },
					},
				},
			},
			passthroughAnimatedPropExplicitValues = passthroughAnimatedPropExplicitValues,
		},
		React.cloneElement(child, {
			style = styles.fill,
			onLayout = nil,
		})
	)
end

styles = StyleSheet.create({ header = { zIndex = 10, position = "relative" }, fill = { flex = 1 } })

return ScrollViewStickyHeader