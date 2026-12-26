local CollectionService = game:GetService("CollectionService")
local Impressions = script:FindFirstAncestor("Impressions")
local parent = Impressions.Parent

local Roact = require(parent.Roact)
local ArgCheck = require(parent.ArgCheck)
local t = require(parent.t)
local SharedFlags = require(parent.SharedFlags)
local Constants = require(script.Parent.Constants)

local FFlagLuaAppUseScreenFillBoundsForFrameBoundsImpressions = SharedFlags.FFlagLuaAppUseScreenFillBoundsForFrameBoundsImpressions

local FFlagLuaAppSduiGameDwell = SharedFlags.FFlagLuaAppSduiGameDwell
local defineFastFlag = game:DefineFastFlag("LuaAppImpressionsSkipHiddenItems", false)

local ImpressionDetectorWithoutNavigation = Roact.PureComponent:extend("ImpressionsDetectorWithoutNavigation")

ImpressionDetectorWithoutNavigation.validateProps = t.strictInterface({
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
	visibilityObserver = if FFlagLuaAppSduiGameDwell then t.optional(t.table) else nil,

	isFocused = t.optional(t.boolean),
	navigation = t.optional(t.table),
})

ImpressionDetectorWithoutNavigation.defaultProps = {
	scanDebounceSeconds = 1,
	viewFillPercent = 0.25,
}

function ImpressionDetectorWithoutNavigation:init()
	self.isMounted = false
	self.lastImpressionTick = nil
	self.nextImpressionTick = nil
	if FFlagLuaAppSduiGameDwell then
		self.visibilityObserverCleanup = nil
	end
	if defineFastFlag then
		self.hiddenAncestorConnections = {}
	end
end

local function findHiddenAncestor(guiObject, dict)
	local list = {}
	local hiddenAncestor = false
	local instance = guiObject
	while instance ~= nil and not instance:IsA("LayerCollector") do
		local entry = dict[instance]
		if entry ~= nil then
			hiddenAncestor = entry
			break
		end
		table.insert(list, instance)
		if instance:IsA("GuiObject") and not instance.Visible then
			hiddenAncestor = instance
			break
		end
		instance = instance.Parent
	end
	for _, item in list do
		dict[item] = hiddenAncestor
	end
	return hiddenAncestor or nil
end

function ImpressionDetectorWithoutNavigation:_disconnectHiddenAncestors()
	for _, hiddenAncestorConnection in self.hiddenAncestorConnections do
		hiddenAncestorConnection:Disconnect()
	end
	table.clear(self.hiddenAncestorConnections)
end

function ImpressionDetectorWithoutNavigation:_rescanWhenShown(hiddenAncestor)
	local hiddenAncestorConnections = self.hiddenAncestorConnections
	if hiddenAncestorConnections[hiddenAncestor] ~= nil then
		return
	end
	hiddenAncestorConnections[hiddenAncestor] = hiddenAncestor:GetPropertyChangedSignal("Visible"):Once(function()
		hiddenAncestorConnections[hiddenAncestor] = nil
		game:GetService("RunService").Heartbeat:Once(function()
			self:_requestImpressions()
		end)
	end)
end

if FFlagLuaAppSduiGameDwell then
	function ImpressionDetectorWithoutNavigation:_attachVisibilityObserver()
		if self.props.visibilityObserver then
			self.visibilityObserverCleanup = self.props.visibilityObserver.attach(function()
				self:_requestImpressions()
			end, self.props.scanDebounceSeconds)
		end
	end
end

function ImpressionDetectorWithoutNavigation:_boundingBoxIntersectsView(guiObject): boolean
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

function ImpressionDetectorWithoutNavigation:_isInstanceVisible(guiObject): boolean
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

function ImpressionDetectorWithoutNavigation:_calculateImpressions()
	if not self.isMounted then
		return
	end
	if self.props.isFocused == false then
		return
	end

	self.lastImpressionTick = tick()
	if defineFastFlag then
		self:_disconnectHiddenAncestors()
	end

	if self.props.parentRef ~= nil then
		local current = self.props.parentRef.current
		if current == nil or not self:_boundingBoxIntersectsView(current) then
			if FFlagLuaAppSduiGameDwell and self.props.visibilityObserver then
				self.props.visibilityObserver.sample({}, current ~= nil)
			end
			return
		end
	end

	local impressionsTag = self.props.impressionsTag
	local attributes = {}

	local list = if FFlagLuaAppSduiGameDwell and self.props.visibilityObserver then {} else nil

	local instances = CollectionService:GetTagged(impressionsTag)

	local v = if defineFastFlag then {} else nil

	for _, guiObject in ipairs(instances) do
		local attribute = guiObject:GetAttribute(Constants.ItemIndex)
		if attribute then
			local instanceVisible = guiObject:IsA("GuiObject") and self:_isInstanceVisible(guiObject)
			if instanceVisible and v ~= nil then
				local hiddenAncestor = findHiddenAncestor(guiObject, v)
				if hiddenAncestor ~= nil then
					self:_rescanWhenShown(hiddenAncestor)
					instanceVisible = false
				end
			end
			if instanceVisible then
				if FFlagLuaAppSduiGameDwell and list then
					table.insert(list, attribute)
				end
				if self.props.filterImpressionFunc == nil or self.props.filterImpressionFunc(attribute) then
					table.insert(attributes, attribute)
				end
			end
		end
	end

	if FFlagLuaAppSduiGameDwell and list then
		self.props.visibilityObserver.sample(list, true)
	end

	if #attributes > 0 then
		ArgCheck.assert(self.props.onImpressionsDetected ~= nil)
		self.props.onImpressionsDetected(attributes)
	end
end

function ImpressionDetectorWithoutNavigation:_requestImpressions()
	if not self.isMounted then
		return
	end
	if self.props.isFocused == false then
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

function ImpressionDetectorWithoutNavigation:render()
	return nil
end

function ImpressionDetectorWithoutNavigation:didMount()
	self.isMounted = true
	if FFlagLuaAppSduiGameDwell then
		self:_attachVisibilityObserver()
	end
	self:_requestImpressions()
	if self.props.onRequestImpressionsSignal then
		self.onRequestImpressionsConnection = self.props.onRequestImpressionsSignal:connect(function()
			self:_requestImpressions()
		end)
	end
end

function ImpressionDetectorWithoutNavigation:willUnmount()
	self.isMounted = false
	if defineFastFlag then
		self:_disconnectHiddenAncestors()
	end
	if FFlagLuaAppSduiGameDwell and self.visibilityObserverCleanup then
		self.visibilityObserverCleanup("teardown")
		self.visibilityObserverCleanup = nil
	end
	if self.onRequestImpressionsConnection ~= nil then
		self.onRequestImpressionsConnection:disconnect()
		self.onRequestImpressionsConnection = nil
	end
end

function ImpressionDetectorWithoutNavigation:didUpdate(p, _)
	if FFlagLuaAppSduiGameDwell then
		if p.visibilityObserver ~= self.props.visibilityObserver then
			if self.visibilityObserverCleanup then
				self.visibilityObserverCleanup("collectionReplaced")
				self.visibilityObserverCleanup = nil
			end
			self:_attachVisibilityObserver()
		elseif self.props.visibilityObserver and p.isFocused ~= self.props.isFocused then
			self.props.visibilityObserver.focusChanged(self.props.isFocused ~= false)
		end
	end

	self:_requestImpressions()
end

return ImpressionDetectorWithoutNavigation