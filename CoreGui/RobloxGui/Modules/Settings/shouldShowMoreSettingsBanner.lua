local CorePackages = game:GetService("CorePackages")

local isPioneerLaunch = require(CorePackages.Workspace.Packages.PioneerUtils).isPioneerLaunch

local currentAccessResponseEnum

local function getAccessResponseEnum() -- 2 equivalent calls inferred from this helper
	local currentAccessResponseEnum2 = currentAccessResponseEnum
	if currentAccessResponseEnum2 then
		return currentAccessResponseEnum2
	end

	local accessResponseEnum = require(CorePackages.Workspace.Packages.AccountUpgrade.Eligibility).AccessResponseEnum
	currentAccessResponseEnum = accessResponseEnum
	return accessResponseEnum
end

local function defaultGetAvailability()
	local Eligibility = require(CorePackages.Workspace.Packages.AccountUpgrade.Eligibility)
	local AccountUpgradeFlow = require(CorePackages.Workspace.Packages.AccountUpgrade.AccountUpgradeFlow)
	return Eligibility.getAvailability(AccountUpgradeFlow.Pioneer)
end

local object = setmetatable({}, { __mode = "k" })

local function getAvailabilityOnce(callback) -- 1 equivalent call inferred from this helper
	local entry = object[callback]
	if entry then
		return entry
	end

	local result = callback()

	if result.access == getAccessResponseEnum().Denied then -- inferred equivalent call
		object[callback] = result
	end

	return result
end

local function shouldShowMoreSettingsBanner(a, b): boolean
	if not (a or isPioneerLaunch)() then
		return false
	end

	local availabilityOnce = getAvailabilityOnce(b or defaultGetAvailability) -- inferred equivalent call
	return availabilityOnce.access == getAccessResponseEnum().Denied -- inferred equivalent call
end

return shouldShowMoreSettingsBanner