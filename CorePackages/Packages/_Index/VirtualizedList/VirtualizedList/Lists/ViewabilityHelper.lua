-- 10 of 10 functions are the same as in VirtualizedList 1.6.3 (jsdotlua/virtualized-list-lua, MIT) and take their names from there

local srcWorkspace = script.Parent.Parent
local Packages = srcWorkspace.Parent
local LuauPolyfill = require(Packages.LuauPolyfill)
local Array = LuauPolyfill.Array
local Map = LuauPolyfill.Map
local Set = LuauPolyfill.Set
local Object = LuauPolyfill.Object
local console = LuauPolyfill.console
local setTimeout = LuauPolyfill.setTimeout
local clearTimeout = LuauPolyfill.clearTimeout
local invariant = require(srcWorkspace.jsUtils.invariant)

local _isEntirelyVisible
local _getPixelsVisible
local _isViewable

local ViewabilityHelper = {}
ViewabilityHelper.__index = ViewabilityHelper
function ViewabilityHelper.new(config)
	local self = setmetatable({}, ViewabilityHelper)
	if config == nil then
		config = { viewAreaCoveragePercentThreshold = 0 }
	end
	self._hasInteracted = false
	self._timers = Set.new()
	self._viewableIndices = {}
	self._viewableItems = Map.new()
	self._config = config
	return self
end

function ViewabilityHelper:dispose()
	self._timers:forEach(function(p)
		clearTimeout(p)
	end)
end

function ViewabilityHelper:computeViewableItems(
	itemCount: number,
	scrollOffset: number,
	viewportHeight: number,
	getFrameMetrics,
	renderRange
)
	local itemVisiblePercentThreshold = self._config.itemVisiblePercentThreshold
	local viewAreaCoveragePercentThreshold = self._config.viewAreaCoveragePercentThreshold
	local viewAreaMode = viewAreaCoveragePercentThreshold ~= nil
	local viewablePercentThreshold
	if viewAreaMode then
		viewablePercentThreshold = viewAreaCoveragePercentThreshold
	else
		viewablePercentThreshold = itemVisiblePercentThreshold
	end

	invariant(
		viewablePercentThreshold ~= nil
			and (itemVisiblePercentThreshold ~= nil) ~= (viewAreaCoveragePercentThreshold ~= nil),
		"Must set exactly one of itemVisiblePercentThreshold or viewAreaCoveragePercentThreshold"
	)
	local viewableIndices = {}
	if itemCount == 0 then
		return viewableIndices
	end
	local firstVisible = 0

	local ref = renderRange or { first = 1, last = itemCount }
	local first, last = ref.first, ref.last

	if last > itemCount then
		console.warn(
			"Invalid render range computing viewability { renderRange = " .. tostring(renderRange)
				.. ", itemCount = " .. tostring(itemCount) .. " }"
		)
		return {}
	end
	local idx_ = first
	while idx_ <= last do
		local idx = idx_
		local metrics = getFrameMetrics(idx)
		if metrics then
			local top = metrics.offset - scrollOffset
			local bottom = top + metrics.length
			if top < viewportHeight and bottom > 0 then
				firstVisible = idx

				if _isViewable(
					viewAreaMode,
					viewablePercentThreshold,
					top,
					bottom,
					viewportHeight,
					metrics.length
				) then
					table.insert(viewableIndices, idx)
				end
			elseif firstVisible >= 1 then
				break
			end
		end
		idx_ += 1
	end
	return viewableIndices
end

function ViewabilityHelper:onUpdate(
	itemCount: number,
	scrollOffset: number,
	viewportHeight: number,
	getFrameMetrics,
	createViewToken,
	onViewableItemsChanged,
	renderRange
)
	if self._config.waitForInteraction and not self._hasInteracted or itemCount == 0 or not getFrameMetrics(1) then
		return
	end

	local viewableIndices = {}
	if itemCount then
		viewableIndices = self:computeViewableItems(
			itemCount,
			scrollOffset,
			viewportHeight,
			getFrameMetrics,
			renderRange
		)
	end

	if #self._viewableIndices == #viewableIndices and Array.every(self._viewableIndices, function(viewableIndex, key)
		return viewableIndex == viewableIndices[key]
	end) then
		return
	end

	self._viewableIndices = viewableIndices
	if self._config.minimumViewTime then
		local handle
		handle = setTimeout(function()
			self._timers:delete(handle)
			self:_onUpdateSync(viewableIndices, onViewableItemsChanged, createViewToken)
		end, self._config.minimumViewTime)

		self._timers:add(handle)
	else
		self:_onUpdateSync(viewableIndices, onViewableItemsChanged, createViewToken)
	end
end

function ViewabilityHelper:resetViewableIndices()
	self._viewableIndices = {}
end

function ViewabilityHelper:recordInteraction()
	self._hasInteracted = true
end

function ViewabilityHelper:_onUpdateSync(viewableIndicesToCheck, onViewableItemsChanged, createViewToken)
	viewableIndicesToCheck = Array.filter(viewableIndicesToCheck, function(p)
		return Array.includes(self._viewableIndices, p)
	end)
	local prevItems = self._viewableItems
	local nextItems = Map.new(Array.map(viewableIndicesToCheck, function(ii)
		local viewable = createViewToken(ii, true)
		return { viewable.key, viewable }
	end))
	local changed = {}
	for _, key in ipairs(nextItems:keys()) do
		if not prevItems:has(key) then
			table.insert(changed, nextItems:get(key))
		end
	end
	for _, key in ipairs(prevItems:keys()) do
		if not nextItems:has(key) then
			local viewable = prevItems:get(key)
			table.insert(changed, Object.assign({}, viewable, { isViewable = false }))
		end
	end

	if #changed > 0 then
		self._viewableItems = nextItems
		onViewableItemsChanged({
			viewableItems = Array.from(nextItems:values()),
			changed = changed,
			viewabilityConfig = self._config,
		})
	end
end

function _isViewable(
	viewAreaMode: boolean,
	viewablePercentThreshold: number,
	top: number,
	bottom: number,
	viewportHeight: number,
	itemLength: number
): boolean
	if _isEntirelyVisible(top, bottom, viewportHeight) then
		return true
	end
	local pixels = _getPixelsVisible(top, bottom, viewportHeight)
	local percent = 100 * (if viewAreaMode then pixels / viewportHeight else pixels / itemLength)
	return percent >= viewablePercentThreshold
end

function _getPixelsVisible(top: number, bottom: number, viewportHeight: number): number
	local visibleHeight = math.min(bottom, viewportHeight) - math.max(top, 0)
	return math.max(0, visibleHeight)
end

function _isEntirelyVisible(top: number, bottom: number, viewportHeight: number): boolean
	return top >= 0 and bottom <= viewportHeight and bottom > top
end

return ViewabilityHelper