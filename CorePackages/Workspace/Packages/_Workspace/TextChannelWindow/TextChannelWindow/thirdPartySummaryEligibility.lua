local Package = script.Parent.Parent

local Signals = require(Package.Signals)
local SharedFlags = require(Package.SharedFlags)

local RobloxReplicatedStorage = game:GetService("RobloxReplicatedStorage")

local FFlagChatSummariesSettingEnabled = SharedFlags.FFlagChatSummariesSettingEnabled
local FFlagEnableClientSummarySystemMessageOnLua = SharedFlags.FFlagEnableClientSummarySystemMessageOnLua

local function resolveEligible(
	kind: string,
	kind2: string,
	fFlagChatSummariesSettingEnabled: boolean,
	fFlagEnableClientSummarySystemMessageOnLua: boolean
): boolean? -- 1 equivalent call inferred from this helper
	if fFlagChatSummariesSettingEnabled then
		if kind == "AllowThirdPartySummary" then
			return kind2 == "Enabled"
		end
	elseif fFlagEnableClientSummarySystemMessageOnLua and kind == "EligibleForThirdPartySummary" then
		return kind2 == "true"
	end

	return nil
end

local function createThirdPartySummaryEligibility(p: string)
	local signal, fn = Signals.createSignal(false)
	coroutine.wrap(function()
		local expChatFeatureValueChanged = RobloxReplicatedStorage:WaitForChild("ExpChatFeatureValueChanged", 10)
		if not expChatFeatureValueChanged then
			return
		end
		expChatFeatureValueChanged.OnClientEvent:Connect(function(p2: number, p3: string, p4: string)
			if tostring(p2) ~= p then
				return
			end

			local eligible = resolveEligible( -- inferred equivalent call
				p3,
				p4,
				FFlagChatSummariesSettingEnabled,
				FFlagEnableClientSummarySystemMessageOnLua
			)

			if eligible ~= nil then
				fn(eligible)
			end
		end)
	end)()

	return { getIsEligible = signal }
end

return {
	create = createThirdPartySummaryEligibility,
	resolveEligible = resolveEligible,
}