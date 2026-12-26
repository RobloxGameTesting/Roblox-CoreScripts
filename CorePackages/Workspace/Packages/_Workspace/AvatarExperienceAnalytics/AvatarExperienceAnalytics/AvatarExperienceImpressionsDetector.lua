local AvatarExperienceAnalytics = script:FindFirstAncestor("AvatarExperienceAnalytics")
local parent = AvatarExperienceAnalytics.Parent

local Roact = require(parent.Roact)
local RoactRodux = require(parent.RoactRodux)
local ArgCheck = require(parent.ArgCheck)
local t = require(parent.t)
local FFlagUseNavigationSelectors = require(parent.SharedFlags).FFlagUseNavigationSelectors
local Selectors = require(parent.NavigationRodux).Selectors

local SharedFlags = require(parent.SharedFlags)
local FFlagSignalsNavP3gAvatarExperience = SharedFlags.FFlagSignalsNavP3gAvatarExperience

local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)
local FFlagAXCatalogUseViewRecycler = AvatarExperienceFlags.FFlagAXCatalogUseViewRecycler
local ViewRecyclerImpressionsUtils = require(script.Parent.Utils.ViewRecyclerImpressionsUtils)

local React = require(parent.React)
local Cryo = require(parent.Cryo)
local useSignalState = require(parent.SignalsReact).useSignalState

local getLegacyNavigationStore =
	if FFlagSignalsNavP3gAvatarExperience then require(parent.NavigationRodux).GetLegacyNavigationStore else nil

local AvatarExperienceImpressionsDetector = Roact.PureComponent:extend("AvatarExperienceImpressionsDetector")

local function fn(p) -- 1 equivalent call inferred from this helper
	if FFlagUseNavigationSelectors then
		return Selectors.selectCurrentPageName(p)
	end
	local history = p.Navigation.history
	local entry = history[#history]
	local entry2 = entry[#entry]

	return entry2.name
end

AvatarExperienceImpressionsDetector.validateProps = t.strictInterface({
	scanDebounceSeconds = t.optional(t.number),
	viewFillPercent = t.optional(t.number),

	parentRef = t.optional(t.table),
	onRequestImpressionsSignal = t.table,
	viewPortBounds = t.strictInterface({
		min = t.Vector2,
		max = t.Vector2,
	}),
	appPage = t.optional(t.string),
	currentPage = t.optional(t.string),

	pageEligible = if FFlagSignalsNavP3gAvatarExperience then t.optional(t.boolean) else nil,
	pageFilter = t.optional(t.callback),
	collectObjectsFunc = t.optional(t.callback),
	filterImpressionFunc = t.optional(t.callback),
	onImpressionsDetected = t.union(t.callback, t.table),
})

AvatarExperienceImpressionsDetector.defaultProps = {
	scanDebounceSeconds = 1,
	viewFillPercent = 0.25,
}

function AvatarExperienceImpressionsDetector:init()
	self.isMounted = false
	self.lastImpressionTick = nil
	self.nextImpressionTick = nil
end

function AvatarExperienceImpressionsDetector:_isInstanceVisible(guiObject): boolean
	if not guiObject then
		return false
	end

	local viewPortBounds = self.props.viewPortBounds
	ArgCheck.assert(viewPortBounds ~= nil)
	if not viewPortBounds then
		return false
	end

	local vector = viewPortBounds.max - viewPortBounds.min
	ArgCheck.assert(vector.X > 0)
	ArgCheck.assert(vector.Y > 0)
	local vector_2 = vector * self.props.viewFillPercent

	ArgCheck.assert(vector_2.X > 0 and vector_2.Y > 0)
	if vector_2.X <= 0 or vector_2.Y <= 0 then
		return false
	end

	if guiObject.AbsoluteSize.X <= 0 or guiObject.AbsoluteSize.Y <= 0 then
		return false
	end

	local absolutePosition = guiObject.AbsolutePosition
	local position = absolutePosition + guiObject.AbsoluteSize / 2
	local position2 = absolutePosition + guiObject.AbsoluteSize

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

function AvatarExperienceImpressionsDetector:_defaultObjectCollector()
	return self:GetChildren()
end

function AvatarExperienceImpressionsDetector:_calculateImpressions()
	if not self.isMounted then
		return
	end

	if self.props.pageFilter then
		if not self.props.pageFilter(self.props.currentPage) then
			return
		end
	elseif FFlagSignalsNavP3gAvatarExperience then
		if not self.props.pageEligible then
			return
		end
	elseif self.props.appPage ~= self.props.currentPage then
		return
	end

	local current = self.props.parentRef and self.props.parentRef.current
	if not current or not self:_isInstanceVisible(current) then
		return
	end

	self.lastImpressionTick = tick()
	local guiObjects = {}
	local guiObjects2 = (self.props.collectObjectsFunc or self._defaultObjectCollector)(current)
	if guiObjects2 then
		for _, guiObject in guiObjects2 do
			if
				guiObject:IsA("GuiObject")
				and self:_isInstanceVisible(guiObject)
				and (
					not FFlagAXCatalogUseViewRecycler
					or not ViewRecyclerImpressionsUtils.isInHiddenRow(guiObject, current)
				)
				and (self.props.filterImpressionFunc == nil or self.props.filterImpressionFunc(guiObject))
			then
				table.insert(guiObjects, guiObject)
			end
		end
	end

	if #guiObjects > 0 then
		ArgCheck.assert(self.props.onImpressionsDetected ~= nil)
		self.props.onImpressionsDetected(guiObjects)
	end
end

function AvatarExperienceImpressionsDetector:_requestImpressions()
	if not self.isMounted then
		return
	end

	if self.nextImpressionTick ~= nil then
		return
	end

	if not self.props.parentRef or not self.props.parentRef.current then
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

function AvatarExperienceImpressionsDetector:render()
	return nil
end

function AvatarExperienceImpressionsDetector:didMount()
	self.isMounted = true
	self:_requestImpressions()
	if self.props.onRequestImpressionsSignal then
		self.onRequestImpressionsConnection = self.props.onRequestImpressionsSignal:connect(function()
			self:_requestImpressions()
		end)
	end
end

function AvatarExperienceImpressionsDetector:willUnmount()
	self.isMounted = false
	if self.onRequestImpressionsConnection ~= nil then
		self.onRequestImpressionsConnection:disconnect()
		self.onRequestImpressionsConnection = nil
	end
end

function AvatarExperienceImpressionsDetector:didUpdate(_, _)
	self:_requestImpressions()
end
local v

if FFlagSignalsNavP3gAvatarExperience then
	v = function(p)
		local legacyNavigationStore = getLegacyNavigationStore(false)

		local currentPage = useSignalState(legacyNavigationStore.getCurrentPageName)

		local v2
		if p.pageFilter then
			v2 = { currentPage = currentPage }
		else
			v2 = { pageEligible = p.appPage == currentPage }
		end

		return React.createElement(AvatarExperienceImpressionsDetector, Cryo.Dictionary.union(p, v2))
	end
else
	v = RoactRodux.connect(function(p, _)
		return { currentPage = fn(p) } -- inferred equivalent call
	end)(AvatarExperienceImpressionsDetector)
end

return v