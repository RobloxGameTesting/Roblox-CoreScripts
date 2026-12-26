local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local AdCampaignEligibility = require(parent.DataHydration.AdCampaignEligibility)

local useSignalState = SignalsReact.useSignalState
local createComputed = Signals.createComputed

local computed = createComputed(function()
	return nil
end)
local computed2 = createComputed(function()
	return "NotReady"
end)

local function useGetAdCampaignEligibility(p: number?, p2)
	local v
	if p ~= nil and p ~= 0 then
		v = p2 or AdCampaignEligibility.getAdCampaignEligibilityStore(false)
	end

	local fetchEligibility = if v ~= nil then v.getAndFetchEligibility(p) else nil

	local signalState = useSignalState(if fetchEligibility ~= nil then fetchEligibility.data else computed)
	local signalState2 = useSignalState(if fetchEligibility ~= nil then fetchEligibility.status else computed2)

	local signalState3 = if signalState2 == "Ready" then signalState else nil
	return signalState3, signalState2
end

return useGetAdCampaignEligibility