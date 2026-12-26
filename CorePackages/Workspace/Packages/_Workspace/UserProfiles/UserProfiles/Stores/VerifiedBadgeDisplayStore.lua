local UserProfiles = script:FindFirstAncestor("UserProfiles")
local parent = UserProfiles.Parent

local Signals = require(parent.Signals)
local createSignal = Signals.createSignal
local createComputed = Signals.createComputed
local UserProfileStore = require(script.Parent.UserProfileStore)

local dict = {}
local userProfileStore = UserProfileStore.get()

local function getOrCreateUserSignal(key: number) -- 3 equivalent calls inferred from this helper
	if not dict[key] then
		local signal, setter = createSignal(false)
		dict[key] = { getter = signal, setter = setter }
	end
	return dict[key]
end

local function setBadgeVisibility(p: number, badgeVisibility: boolean)
	local userSignal = getOrCreateUserSignal(p) -- inferred equivalent call
	userSignal.setter(badgeVisibility)
end

local function hasUserVerifiedBadge(p: number, userId)
	local namesByUserIds = userProfileStore.fetchNamesByUserIds({ tostring(p) })
	local success, result = pcall(namesByUserIds, userId)
	if not success then
		result = { status = "failed", data = {} }
	end

	if result.status == "success" and #result.data > 0 and result.data[1].getIsVerified then
		return result.data[1].getIsVerified(userId)
	end

	return false
end

local function getBadgeVisibilitySignal(p: number)
	local userSignal = getOrCreateUserSignal(p) -- inferred equivalent call
	return createComputed(function(p2)
		local userVerifiedBadge = hasUserVerifiedBadge(p, p2)
		local getter = userSignal.getter(p2)
		return userVerifiedBadge and getter
	end)
end

local function isBadgeVisible(p: number)
	local userVerifiedBadge = hasUserVerifiedBadge(p, false)
	local userSignal = getOrCreateUserSignal(p) -- inferred equivalent call

	local getter = userSignal.getter(false)

	return userVerifiedBadge and getter
end

local function reset()
	dict = {}
end

local v = {
	setBadgeVisibility = setBadgeVisibility,
	getBadgeVisibilitySignal = getBadgeVisibilitySignal,
	isBadgeVisible = isBadgeVisible,
	reset = reset,
}

return {
	get = function()
		return v
	end,
}