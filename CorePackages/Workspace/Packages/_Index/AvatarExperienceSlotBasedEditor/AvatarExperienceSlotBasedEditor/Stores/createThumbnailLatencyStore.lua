local AvatarExperienceSlotBasedEditor = script:FindFirstAncestor("AvatarExperienceSlotBasedEditor")
local parent = AvatarExperienceSlotBasedEditor.Parent

local Signals = require(parent.Signals)

local function createThumbnailLatencyStore()
	local signal, fn = Signals.createSignal(nil)
	local signal2, fn2 = Signals.createSignal(nil)
	local signal3, fn3 = Signals.createSignal({})

	local computed = Signals.createComputed(function(p): boolean
		for _, v in signal3(p) do
			if v then
				return true
			end
		end
		return false
	end)

	local dict = {}
	local function getIsLoaded(key: string)
		local entry = dict[key]
		if entry then
			return entry
		end
		local computed = Signals.createComputed(function(p)
			return signal3(p)[key] == true
		end)
		dict[key] = computed
		return computed
	end

	local function startTracking()
		fn(os.clock())
		fn2(nil)
		fn3({})
	end

	local function appendThumbnail(key: string)
		local result = signal3(false)
		if result[key] ~= nil then
			return
		end
		local clone = table.clone(result)
		clone[key] = false
		fn3(clone)
	end

	local function setThumbnailLoaded(thumbnailLoaded: string)
		local result = signal3(false)
		if result[thumbnailLoaded] == true then
			return
		end
		local clone = table.clone(result)
		clone[thumbnailLoaded] = true
		fn3(clone)
	end

	local function endTracking()
		fn2(os.clock())
	end

	return {
		getStartTime = signal,
		getEndTime = signal2,
		getThumbnailMap = signal3,
		getAnyLoaded = computed,
		getIsLoaded = getIsLoaded,
		startTracking = startTracking,
		appendThumbnail = appendThumbnail,
		setThumbnailLoaded = setThumbnailLoaded,
		endTracking = endTracking,
	}
end

return createThumbnailLatencyStore