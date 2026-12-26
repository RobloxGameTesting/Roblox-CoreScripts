local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local React = require(parent.React)
local MomentsCommon = require(parent.MomentsCommon)

local sampleWindow = require(script.Parent.sampleWindow)

local RunService = game:GetService("RunService")
local VideoService = game:GetService("VideoService")

local defaultConfig = sampleWindow.defaultConfig

local function useVideoScrubPreview(p, flag: boolean, callback)
	local contentA, setContentA = React.useBinding(nil)
	local contentB, setContentB = React.useBinding(nil)
	local frontIsA, setFrontIsA = React.useBinding(true)
	local ref = React.useRef(nil)
	local ref2 = React.useRef(nil)
	local isLoading, setIsLoading = React.useState(true)

	local ref3 = React.useRef(nil)
	local ref4 = React.useRef(false)
	local ref5 = React.useRef(0)
	local ref6 = React.useRef(false)
	local ref7 = React.useRef(false)
	local ref8 = React.useRef(0)
	local ref9 = React.useRef(nil)
	local ref10 = React.useRef(false)
	local ref11 = React.useRef(0)
	local ref12 = React.useRef({})

	local ref13 = React.useRef(nil)
	if ref13.current == nil then
		ref13.current = { byTime = {}, set = {}, times = {} }
	end
	local current = ref13.current

	local function rebuildCache()
		local set = {}
		local times = {}
		for time in current.byTime do
			set[time] = true
			table.insert(times, time)
		end
		table.sort(times)
		current.set = set
		current.times = times
	end

	local function getRange()
		if p ~= nil and p.region ~= nil then
			return { min = p.region.startTime, max = p.region.endTime }
		end
		return { min = 0, max = ref5.current }
	end

	local function ensureSampler() -- 1 equivalent call inferred from this helper
		if ref3.current ~= nil or ref4.current or p == nil then
			return
		end
		ref4.current = true
		local current = ref8.current
		local content = p.content
		task.spawn(function()
			local success, result = pcall(function()
				return VideoService:CreateVideoSamplerAsync(content, { Size = Enum.VideoSampleSize.Small })
			end)
			if current ~= ref8.current then
				return
			end
			ref4.current = false
			if not success then
				warn(`[moments] scrub preview sampler failed: {tostring(result)}`)
				return
			end
			ref3.current = result
			ref5.current = result.TimeLength or 0
		end)
	end

	local function runFetch(fetch) -- 1 equivalent call inferred from this helper
		ref6.current = true
		local refCurrent = ref8.current
		task.spawn(function()
			local current2 = ref3.current
			local success, result = pcall(function()
				return current2:GetSamplesAtTimesAsync(fetch)
			end)
			if refCurrent ~= ref8.current then
				return
			end
			ref6.current = false
			if not success then
				return
			end
			for k, item in fetch do
				local guiObject = result[k]
				if guiObject ~= nil and guiObject.Image ~= nil then
					current.byTime[item] = guiObject.Image
				end
			end
			rebuildCache()
		end)
	end

	local function tick()
		local result = callback()
		if result == nil then
			return
		end
		local range = getRange()
		if range.max <= range.min then
			return
		end

		local position = range.min + result * (range.max - range.min)

		local now = os.clock()
		local refCurrent = ref12.current
		table.insert(refCurrent, { time = now, position = position })
		while #refCurrent > 1 and now - refCurrent[1].time > 0.12 do
			table.remove(refCurrent, 1)
		end
		local estimateVelocity = sampleWindow.estimateVelocity(refCurrent)

		local planTargets = sampleWindow.planTargets(position, estimateVelocity, range, defaultConfig)
		local diff = sampleWindow.diff(planTargets, current.set)

		if #diff.evict > 0 then
			for _, key in diff.evict do
				current.byTime[key] = nil
			end
			rebuildCache()
		end

		if not ref6.current and #diff.fetch > 0 and ref3.current ~= nil then
			runFetch(diff.fetch) -- inferred equivalent call
		end

		if ref10.current then
			local flag = not frontIsA:getValue()
			local current2 = if flag then ref.current else ref2.current
			local elapsed = os.clock() - ref11.current
			if current2 == nil or current2.IsLoaded or elapsed >= 0.2 then
				setFrontIsA(flag)
				ref10.current = false
				if not ref7.current then
					ref7.current = true
					setIsLoading(false)
				end
			end
		end

		local frameTime = sampleWindow.selectFrameTime(position, current.times)
		local current2 = if frameTime ~= nil then current.byTime[frameTime] else nil
		if current2 ~= nil and current2 ~= ref9.current then
			ref9.current = current2
			if frontIsA:getValue() then
				setContentB(current2)
			else
				setContentA(current2)
			end

			ref11.current = os.clock()
			ref10.current = true
		end
	end

	React.useEffect(function()
		if not flag or p == nil then
			return
		end
		ensureSampler() -- inferred equivalent call
		ref12.current = {}
		local renderSteppedConnection = RunService.RenderStepped:Connect(tick)
		return function()
			renderSteppedConnection:Disconnect()
		end
	end, { flag, p })

	React.useEffect(function()
		return function()
			ref8.current += 1
			local current = ref3.current
			if current ~= nil then
				pcall(function()
					current:Destroy()
				end)
			end
			ref3.current = nil
			ref13.current = { byTime = {}, set = {}, times = {} }
		end
	end, {})

	return {
		contentA = contentA,
		contentB = contentB,
		frontIsA = frontIsA,
		imageARef = ref,
		imageBRef = ref2,
		isLoading = isLoading,
	}
end

return useVideoScrubPreview