local HttpService = game:GetService("HttpService")
local PlayWithRewardState = script:FindFirstAncestor("PlayWithRewardState")
local parent = PlayWithRewardState.Parent
local mutedError = require(parent.Loggers).mutedError
local t = require(parent.t)

local FFlagLuaAppEnableContainedRewardUi = require(script.Parent.FFlagLuaAppEnableContainedRewardUi)

local interface = t.interface({
	titleText = t.string,
	subtitleText = t.string,
	buttonText = t.string,
	coachmarkTitleText = t.string,
	coachmarkSubtitleText = t.string,
	showButton = t.boolean,
	variantId = t.string,
	keepRewardContained = if FFlagLuaAppEnableContainedRewardUi then t.optional(t.boolean) else nil,
})

local PlayWithRewardExperimentData = {}

local v = {
	titleText = "",
	subtitleText = "",
	buttonText = "",
	coachmarkTitleText = "",
	coachmarkSubtitleText = "",
	showButton = false,
	variantId = "",
	keepRewardContained = if FFlagLuaAppEnableContainedRewardUi then false else nil,
}

function PlayWithRewardExperimentData.fromJsonData(json: string)
	local clone = table.clone(v)

	local success, result = pcall(function()
		return HttpService:JSONDecode(json)
	end)

	if success then
		local success2, result2 = interface(result)
		if not success2 then
			mutedError(`PlayWithRewardExperimentData invalid: {tostring(result2)}`)
			return clone
		end

		clone.titleText = result.titleText
		clone.subtitleText = result.subtitleText
		clone.buttonText = result.buttonText
		clone.coachmarkTitleText = result.coachmarkTitleText
		clone.coachmarkSubtitleText = result.coachmarkSubtitleText
		clone.showButton = result.showButton
		clone.variantId = result.variantId
		if FFlagLuaAppEnableContainedRewardUi then
			clone.keepRewardContained = result.keepRewardContained or false
		end
	end

	return clone
end

return PlayWithRewardExperimentData