local v
local v2 = false
local v3 = true

local function getAvatarLastEquippedState()
	return v
end

local function setAvatarLastEquippedState(p)
	v = p
end

local function getChangedLayeredMakeupSorting()
	return v2
end

local function setChangedLayeredMakeupSorting(flag: boolean)
	v2 = flag
end

local function getShouldRevertLastEquippedState()
	return v3
end

local function setShouldRevertLastEquippedState(flag: boolean)
	v3 = flag
end

return {
	getAvatarLastEquippedState = getAvatarLastEquippedState,
	setAvatarLastEquippedState = setAvatarLastEquippedState,
	getChangedLayeredMakeupSorting = getChangedLayeredMakeupSorting,
	setChangedLayeredMakeupSorting = setChangedLayeredMakeupSorting,
	getShouldRevertLastEquippedState = getShouldRevertLastEquippedState,
	setShouldRevertLastEquippedState = setShouldRevertLastEquippedState,
}