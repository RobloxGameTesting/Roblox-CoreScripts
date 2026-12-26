local GameDetail = script:FindFirstAncestor("GameDetail")
local parent = GameDetail.Parent
local Signals = require(parent.Signals)

local AgeCheckUpsellDismissedData = require(script.Parent.AgeCheckUpsellDismissedData)

local dict = {}

local function getOrCreate(key: string) -- 2 equivalent calls inferred from this helper
	local v = dict[key]
	if not v then
		local signal, set = Signals.createSignal(false)
		v = { get = signal, set = set }
		dict[key] = v
	end
	return v
end

local function setAgeCheckUpsellRendered(kind: string, ageCheckUpsellRendered: boolean)
	if kind == nil or kind == "" then
		return
	end
	getOrCreate(kind).set(ageCheckUpsellRendered) -- inferred equivalent call
end

local function getIsAgeCheckUpsellRendered(seconds, kind: string?)
	if kind == nil or kind == "" then
		return false
	end
	if AgeCheckUpsellDismissedData.getIsAgeCheckUpsellDismissed(seconds) then
		return false
	end
	return getOrCreate(kind).get(seconds) -- inferred equivalent call
end

return {
	getIsAgeCheckUpsellRendered = getIsAgeCheckUpsellRendered,
	setAgeCheckUpsellRendered = setAgeCheckUpsellRendered,
}