local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Signals = require(parent.Signals)
local Signal = require(parent.AppCommonLib).Signal

local DataStructures = require(AppChat.DataStructures)
local ArraySet = DataStructures.ArraySet

local function createSelectedUsersStore()
	local signal, fn = Signals.createSignal(0)

	local signal2, fn2 = Signals.createSignal(ArraySet.new({}))

	local computed = Signals.createComputed(function(p): boolean
		local result = signal2(p)
		local result2 = signal(p)
		return result:size() < result2
	end)

	local computed2 = Signals.createComputed(function(p)
		local result = signal2(p)
		return result:size()
	end)

	local computed3 = Signals.createComputed(function(p)
		local result = signal2(p)
		return result:toArray()
	end)

	local signal3 = Signal.new()

	local dict = {}

	local dict2 = {}

	local function emitMaxSizeExceeded() -- 1 equivalent call inferred from this helper
		signal3:fire()
	end

	local function setMaxSize(maxSize: number)
		fn(function(_)
			return maxSize
		end)
	end

	local function onMaxSizeExceeded(callback)
		local connection = signal3:connect(callback)

		return function()
			connection:disconnect()
		end
	end

	local function getSelectedUserIdsCount()
		return computed2
	end

	local function getSelectedUserIdAtIndex(key: number)
		if not dict[key] then
			dict[key] = Signals.createComputed(function(p)
				local result = signal2(p)
				return result:at(key)
			end)
		end
		return dict[key]
	end

	local function getIsUserSelected(key: string)
		if not dict2[key] then
			dict2[key] = Signals.createComputed(function(p)
				local result = signal2(p)
				return result:has(key)
			end)
		end
		return dict2[key]
	end

	local function getMaxSize()
		return signal
	end

	local function getSelectedUserIdsArray()
		return computed3
	end

	local function addUserId(p: string): boolean
		local result = signal2(false)

		if result:has(p) then
			return true
		end

		if not computed(false) then
			emitMaxSizeExceeded() -- inferred equivalent call
			return false
		end

		fn2(function(object)
			local clone = object:clone()
			clone:add(p)
			return clone
		end)

		return true
	end

	local function removeUserId(p: string) -- 1 equivalent call inferred from this helper
		fn2(function(object)
			if object:has(p) then
				local clone = object:clone()
				clone:remove(p)
				return clone
			end
			return object
		end)
	end

	local function toggleUserId(p: string)
		local result = signal2(false)

		if result:has(p) then
			removeUserId(p) -- inferred equivalent call
			return true
		end
		return addUserId(p)
	end

	local function clearStore()
		signal3 = Signal.new()
		dict = {}
		dict2 = {}
		fn2(function(_)
			return ArraySet.new({})
		end)
	end

	local function hasUserId(p: string)
		local result = signal2(false)
		return result:has(p)
	end

	local function getCount()
		local result = signal2(false)
		return result:size()
	end

	return {
		setMaxSize = setMaxSize,
		getSelectedUserIdsCount = getSelectedUserIdsCount,
		getSelectedUserIdAtIndex = getSelectedUserIdAtIndex,
		getIsUserSelected = getIsUserSelected,
		getMaxSize = getMaxSize,
		getSelectedUserIdsArray = getSelectedUserIdsArray,
		addUserId = addUserId,
		removeUserId = removeUserId,
		toggleUserId = toggleUserId,
		clearStore = clearStore,
		onMaxSizeExceeded = onMaxSizeExceeded,
		hasUserId = hasUserId,
		getCount = getCount,
	}
end

return createSelectedUsersStore