local CollectionService = game:GetService("CollectionService")
local Impressions = script:FindFirstAncestor("Impressions")
local parent = Impressions.Parent

local Roact = require(parent.Roact)
local ArgCheck = require(parent.ArgCheck)
local t = require(parent.t)
local withNavigationFocus = require(parent.RoactNavigation).withNavigationFocus
local SharedFlags = require(parent.SharedFlags)

local FFlagLuaAppUseScreenFillBoundsForFrameBoundsImpressions = SharedFlags.FFlagLuaAppUseScreenFillBoundsForFrameBoundsImpressions
local FFlagEnableOnScreenAPIIntegration = SharedFlags.FFlagEnableOnScreenAPIIntegration

local Constants = require(script.Parent.Constants)
local ImpressionDetectorWithoutNavigation = require(script.Parent.ImpressionDetectorWithoutNavigation)

local ImpressionsDetector = Roact.PureComponent:extend("ImpressionsDetector")

ImpressionsDetector.validateProps = t.strictInterface({
	scanDebounceSeconds = t.optional(t.number),
	viewFillPercent = t.optional(t.number),
	parentRef = t.optional(t.table),
	impressionsTag = t.string,
	onRequestImpressionsSignal = t.table,

	viewPortBounds = t.strictInterface({
		min = t.Vector2,
		max = t.Vector2,
	}),

	viewPortFillBounds = if FFlagLuaAppUseScreenFillBoundsForFrameBoundsImpressions
		then t.optional(t.strictInterface({
			min = t.Vector2,
			max = t.Vector2,
		}))
		else nil,

	filterImpressionFunc = t.optional(t.callback),
	onImpressionsDetected = t.union(t.callback, t.table),
	skipZeroSizes = t.optional(t.boolean),

	isFocused = t.boolean,
	navigation = t.table,
})

ImpressionsDetector.defaultProps = {
	scanDebounceSeconds = 1,
	viewFillPercent = 0.25,
}

function ImpressionsDetector:init()
	self.isMounted = false
	self.lastImpressionTick = nil
	self.nextImpressionTick = nil
end

function ImpressionsDetector:_boundingBoxIntersectsView(guiObject): boolean
	if not guiObject then
		return false
	end

	local viewPortBounds = self.props.viewPortBounds
	ArgCheck.assert(viewPortBounds ~= nil)
	if not viewPortBounds then
		return false
	end

	local absoluteSize = guiObject.AbsoluteSize
	local absolutePosition = guiObject.AbsolutePosition
	local position = absolutePosition + absoluteSize

	local flag = position.X > viewPortBounds.min.X and absolutePosition.X < viewPortBounds.max.X
	local flag2 = position.Y > viewPortBounds.min.Y and absolutePosition.Y < viewPortBounds.max.Y

	if flag and flag2 then
		return true
	end

	return false
end

function ImpressionsDetector:_isInstanceVisible(guiObject): boolean
	if not self:_boundingBoxIntersectsView(guiObject) then
		return false
	end

	local viewPortBounds = self.props.viewPortBounds
	ArgCheck.assert(viewPortBounds ~= nil)

	local bounds = FFlagLuaAppUseScreenFillBoundsForFrameBoundsImpressions and self.props.viewPortFillBounds
		or viewPortBounds

	local vector = bounds.max - bounds.min
	if vector.X <= 0 or vector.Y <= 0 then
		return false
	end
	local vector_2 = vector * self.props.viewFillPercent

	ArgCheck.assert(vector_2.X > 0 and vector_2.Y > 0)
	if vector_2.X <= 0 or vector_2.Y <= 0 then
		return false
	end

	local absolutePosition = guiObject.AbsolutePosition
	local absoluteSize = guiObject.AbsoluteSize
	if self.props.skipZeroSizes and (absoluteSize.X == 0 or absoluteSize.Y == 0) then
		return false
	end

	local position = absolutePosition + absoluteSize / 2
	local position2 = absolutePosition + absoluteSize

	local flag = position.X > viewPortBounds.min.X and position.X < viewPortBounds.max.X
	local flag2 = position.Y > viewPortBounds.min.Y and position.Y < viewPortBounds.max.Y
	if flag and flag2 then
		return true
	end

	local max = absolutePosition:Max(viewPortBounds.min)
	local min = position2:Min(viewPortBounds.max)
	local vector_3 = min - max

	local flag3 = vector_3.X >= vector_2.X

	if flag2 and flag3 then
		return true
	end

	local flag4 = vector_3.Y >= vector_2.Y

	if flag and flag4 then
		return true
	end

	if flag3 and flag4 then
		return true
	end

	return false
end

function ImpressionsDetector:_calculateImpressions()
	if not self.isMounted then
		return
	end

	if not self.props.isFocused then
		return
	end

	self.lastImpressionTick = tick()

	if self.props.parentRef ~= nil then
		local current = self.props.parentRef.current
		if current == nil or not self:_boundingBoxIntersectsView(current) then
			return
		end
	end

	local impressionsTag = self.props.impressionsTag
	local attributes = {}

	local instances = CollectionService:GetTagged(impressionsTag)
	for _, guiObject in ipairs(instances) do
		local attribute = guiObject:GetAttribute(Constants.ItemIndex)
		if
			attribute
			and guiObject:IsA("GuiObject")
			and self:_isInstanceVisible(guiObject)
			and (self.props.filterImpressionFunc == nil or self.props.filterImpressionFunc(attribute))
		then
			table.insert(attributes, attribute)
		end
	end

	if #attributes > 0 then
		ArgCheck.assert(self.props.onImpressionsDetected ~= nil)
		self.props.onImpressionsDetected(attributes)
	end
end

function ImpressionsDetector:_requestImpressions()
	if not self.isMounted then
		return
	end

	if not self.props.isFocused then
		return
	end

	if self.nextImpressionTick ~= nil then
		return
	end

	if not self.props.impressionsTag then
		return
	end

	local timeLeft = 0
	if self.lastImpressionTick ~= nil then
		self.nextImpressionTick = self.lastImpressionTick + self.props.scanDebounceSeconds
		timeLeft = self.nextImpressionTick - tick()
	end
	if timeLeft > 0 then
		task.delay(timeLeft, function()
			ArgCheck.assert(self.nextImpressionTick ~= nil and tick() > self.nextImpressionTick)
			self.nextImpressionTick = nil
			self:_calculateImpressions()
		end)
	else
		self.nextImpressionTick = nil
		self:_calculateImpressions()
	end
end

function ImpressionsDetector:render()
	return nil
end

function ImpressionsDetector:didMount()
	self.isMounted = true
	self:_requestImpressions()
	if self.props.onRequestImpressionsSignal then
		self.onRequestImpressionsConnection = self.props.onRequestImpressionsSignal:connect(function()
			self:_requestImpressions()
		end)
	end
end

function ImpressionsDetector:willUnmount()
	self.isMounted = false
	if self.onRequestImpressionsConnection ~= nil then
		self.onRequestImpressionsConnection:disconnect()
		self.onRequestImpressionsConnection = nil
	end
end

function ImpressionsDetector:didUpdate(_, _)
	self:_requestImpressions()
end

if FFlagEnableOnScreenAPIIntegration then
	local useIsRouteOnScreen = require(parent.RobloxAppNavigation).useIsRouteOnScreen
	local function ImpressionsDetectorOnScreenFocus(props)
		local isFocused = useIsRouteOnScreen()
		if isFocused == props.isFocused then
			return Roact.createElement(ImpressionDetectorWithoutNavigation, props)
		end
		local clone = table.clone(props)
		clone.isFocused = isFocused
		return Roact.createElement(ImpressionDetectorWithoutNavigation, clone)
	end
	return ImpressionsDetectorOnScreenFocus
end

local result = withNavigationFocus(ImpressionDetectorWithoutNavigation)

return result