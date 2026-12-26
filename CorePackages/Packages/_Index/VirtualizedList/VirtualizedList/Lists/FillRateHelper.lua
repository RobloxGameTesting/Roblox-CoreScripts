-- 8 of 8 functions are the same as in VirtualizedList 1.6.3 (jsdotlua/virtualized-list-lua, MIT) and take their names from there

local Packages = script.Parent.Parent.Parent
local LuauPolyfill = require(Packages.LuauPolyfill)
local console = LuauPolyfill.console
local Array = LuauPolyfill.Array
local Object = LuauPolyfill.Object

local Info = {}
Info.__index = Info
function Info.new()
	local self = (setmetatable({}, Info))
	self.any_blank_count = 0
	self.any_blank_ms = 0
	self.any_blank_speed_sum = 0
	self.mostly_blank_count = 0
	self.mostly_blank_ms = 0
	self.pixels_blank = 0
	self.pixels_sampled = 0
	self.pixels_scrolled = 0
	self.total_time_spent = 0
	self.sample_count = 0
	return self
end

local _listeners = {}
local _minSampleCount = 10
local _sampleRate

local FillRateHelper = {}
FillRateHelper.__index = FillRateHelper

function FillRateHelper.new(getFrameMetrics)
	local self = (setmetatable({}, FillRateHelper))
	self._anyBlankStartTime = nil
	self._enabled = false
	self._info = Info.new()
	self._mostlyBlankStartTime = nil
	self._samplesStartTime = nil
	self._getFrameMetrics = getFrameMetrics
	if _sampleRate then
		self._enabled = _sampleRate > math.random()
	else
		self._enabled = math.random() < 0
	end
	self:_resetData()
	return self
end

function FillRateHelper.addListener(callback)
	if _sampleRate == nil then
		console.warn("Call `FillRateHelper.setSampleRate` before `addListener`.")
	end
	table.insert(_listeners, callback)
	return {
		remove = function()
			_listeners = Array.filter(_listeners, function(listener)
				return callback ~= listener
			end)
		end,
	}
end

function FillRateHelper.setSampleRate(sampleRate: number)
	_sampleRate = sampleRate
end

function FillRateHelper.setMinSampleCount(minSampleCount: number)
	_minSampleCount = minSampleCount
end

function FillRateHelper:activate()
	if self._enabled and self._samplesStartTime == nil then
		self._samplesStartTime = os.clock()
	end
end

function FillRateHelper:deactivateAndFlush()
	if not self._enabled then
		return
	end
	local start = self._samplesStartTime
	if start == nil then
		return
	end

	if self._info.sample_count < _minSampleCount then
		self:_resetData()
		return
	end
	local total_time_spent = os.clock() - start
	local info = Object.assign({}, self._info, { total_time_spent = total_time_spent })

	Array.forEach(_listeners, function(listener)
		return listener(info)
	end)
	self:_resetData()
end

function FillRateHelper:computeBlankness(props, state, scrollMetrics)
	if not self._enabled or props.getItemCount(props.data) == 0 or self._samplesStartTime == nil then
		return 0
	end

	local dOffset = scrollMetrics.dOffset
	local offset = scrollMetrics.offset
	local velocity = scrollMetrics.velocity
	local visibleLength = scrollMetrics.visibleLength

	self._info.sample_count += 1
	self._info.pixels_sampled += math.round(visibleLength)
	self._info.pixels_scrolled += math.round(math.abs(dOffset or 0))
	local scrollSpeed = math.round(math.abs(velocity or 0) * 1000)

	local now = os.clock() * 1000
	if self._anyBlankStartTime ~= nil then
		self._info.any_blank_ms += now - self._anyBlankStartTime
	end
	self._anyBlankStartTime = nil
	if self._mostlyBlankStartTime ~= nil then
		self._info.mostly_blank_ms += now - self._mostlyBlankStartTime
	end
	self._mostlyBlankStartTime = nil

	local blankTop = 0

	local first = state.first
	local firstFrame = self._getFrameMetrics(first)
	while first <= state.last and (not firstFrame or not firstFrame.inLayout) do
		firstFrame = self._getFrameMetrics(first)
		first += 1
	end

	if firstFrame and first > 1 then
		blankTop = math.min(visibleLength, math.max(0, firstFrame.offset - offset))
	end
	local blankBottom = 0

	local last = state.last
	local lastFrame = self._getFrameMetrics(last)
	while last >= state.first and (not lastFrame or not lastFrame.inLayout) do
		lastFrame = self._getFrameMetrics(last)
		last -= 1
	end

	if lastFrame and last < props.getItemCount(props.data) then
		local bottomEdge = lastFrame.offset + lastFrame.length
		blankBottom = math.min(visibleLength, math.max(0, offset + visibleLength - bottomEdge))
	end
	local pixels_blank = math.round(blankTop + blankBottom)
	local blankness = pixels_blank / visibleLength
	if blankness > 0 then
		self._anyBlankStartTime = now
		self._info.any_blank_speed_sum += scrollSpeed
		self._info.any_blank_count += 1
		self._info.pixels_blank += pixels_blank
		if blankness > 0.5 then
			self._mostlyBlankStartTime = now
			self._info.mostly_blank_count += 1
		end
	elseif scrollSpeed < 0.01 or math.abs(dOffset or 0) < 1 then
		self:deactivateAndFlush()
	end
	return blankness
end

function FillRateHelper:enabled()
	return self._enabled
end

function FillRateHelper:_resetData()
	self._anyBlankStartTime = nil
	self._info = Info.new()
	self._mostlyBlankStartTime = nil
	self._samplesStartTime = nil
end

return FillRateHelper