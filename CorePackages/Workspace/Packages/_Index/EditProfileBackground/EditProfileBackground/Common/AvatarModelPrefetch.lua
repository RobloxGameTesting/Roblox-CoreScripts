local EditProfileBackground = script:FindFirstAncestor("EditProfileBackground")
local parent = EditProfileBackground.Parent
local Promise = require(parent.Promise)
local StandInAvatar = require(EditProfileBackground.Common.StandInAvatar)
local getCharacterAppearanceInfoAsync = require(EditProfileBackground.Common.getCharacterAppearanceInfoAsync)

local FFlagProfileAvatarSeamlessLoad = require(parent.SharedFlags).FFlagProfileAvatarSeamlessLoad
local FFlagProfileAvatarStandInBodyShape = require(parent.SharedFlags).FFlagProfileAvatarStandInBodyShape

local Players = game:GetService("Players")
local ContentProvider = if FFlagProfileAvatarSeamlessLoad then game:GetService("ContentProvider") else nil

local promises = {}

local states = {}
local sequence = 0

local function evictExpiredAndOldest(now: number)
	local count = 0
	local foundKey
	local sequence = math.huge
	for k, state in states do
		if now - state.createdAt > 120 then
			states[k] = nil
		else
			count += 1
			if sequence > state.sequence then
				sequence = state.sequence
				foundKey = k
			end
		end
	end
	if count >= 8 and foundKey ~= nil then
		states[foundKey] = nil
	end
end

local function createModelPromise(key: number) -- 1 equivalent call inferred from this helper
	return Promise.new(function(resolve, reject)
		local success, result = pcall(function()
			return Players:CreateHumanoidModelFromUserIdAsync(key)
		end)
		if success and result then
			resolve(result)
		else
			reject("CharacterModelCreationFailed")
		end
	end)
end

local function createAppearancePromise(p: number) -- 1 equivalent call inferred from this helper
	return Promise.new(function(resolve)
		local success, result = pcall(getCharacterAppearanceInfoAsync, p)
		resolve(if success then result else nil)
	end)
end

local AvatarModelPrefetch = {}

local function startAppearance(state, p: number)
	local appearancePromise = createAppearancePromise(p) -- inferred equivalent call
	state.appearance = appearancePromise
	state.bodyShape = appearancePromise:andThen(function(p)
		return if p then StandInAvatar.fromAppearance(p) else nil
	end)
		:catch(function()
			return nil
		end)

	appearancePromise:andThen(function(p)
		if p == nil and state.appearance == appearancePromise then
			state.appearance = nil
			state.bodyShape = nil
		end
	end)
	return appearancePromise
end

local function getOrCreateEntry(key: number)
	local now = os.clock()
	local state = states[key]
	if state and now - state.createdAt <= 120 then
		return state, nil
	end
	evictExpiredAndOldest(now)
	StandInAvatar.prefetch()
	local modelPromise = createModelPromise(key) -- inferred equivalent call
	sequence += 1
	local state2 = { promise = modelPromise, createdAt = now, sequence = sequence }
	local v = if FFlagProfileAvatarStandInBodyShape then startAppearance(state2, key) else nil
	states[key] = state2
	task.delay(120, function()
		if states[key] == state2 then
			states[key] = nil
		end
	end)

	modelPromise:andThen(function(p)
		task.spawn(pcall, ContentProvider.PreloadAsync, ContentProvider, { p })
	end)
		:catch(function()
			if states[key] == state2 then
				states[key] = nil
			end
		end)
	return state2, v
end

function AvatarModelPrefetch.prefetch(key: number)
	if FFlagProfileAvatarSeamlessLoad then
		getOrCreateEntry(key)
		return
	end
	if promises[key] then
		return
	end

	promises[key] = Promise.new(function(resolve, reject)
		local success, result = pcall(function()
			return Players:CreateHumanoidModelFromUserIdAsync(key)
		end)
		if success and result then
			resolve(result)
		else
			reject("CharacterModelCreationFailed")
		end
	end)
end

function AvatarModelPrefetch.get(key: number)
	if FFlagProfileAvatarSeamlessLoad then
		local entry = getOrCreateEntry(key)
		return entry.promise
	end

	if promises[key] then
		return promises[key]
	end

	AvatarModelPrefetch.prefetch(key)
	return promises[key]
end

function AvatarModelPrefetch.getAppearanceInfo(p: number)
	local entry, appearanceInfo = getOrCreateEntry(p)
	return appearanceInfo or entry.appearance or startAppearance(entry, p)
end

function AvatarModelPrefetch.getBodyShapeStandIn(p: number)
	local entry = getOrCreateEntry(p)
	return entry.bodyShape or Promise.resolve(nil)
end

function AvatarModelPrefetch.clear(key: number)
	if FFlagProfileAvatarSeamlessLoad then
		states[key] = nil
	else
		promises[key] = nil
	end
end

return AvatarModelPrefetch