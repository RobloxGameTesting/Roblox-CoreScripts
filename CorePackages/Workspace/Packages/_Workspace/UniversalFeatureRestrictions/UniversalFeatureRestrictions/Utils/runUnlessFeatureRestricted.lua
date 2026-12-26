local UniversalFeatureRestrictions = script:FindFirstAncestor("UniversalFeatureRestrictions")
local parent = UniversalFeatureRestrictions.Parent

local AbuseVector = require(UniversalFeatureRestrictions.Common.AbuseVector)
local featureRestrictionDisplayDirectSignal = require(UniversalFeatureRestrictions.Signals.featureRestrictionDisplayDirectSignal)
local GetModerationDetail = require(UniversalFeatureRestrictions.Http.GetModerationDetail)
local Types = require(parent.ModerationCommon.Types)
local showFeatureRestrictionDirect = require(UniversalFeatureRestrictions.Utils.showFeatureRestrictionDirect)

local defineFastInt = game:DefineFastInt("UFRRunUnlessFeatureRestrictedTimeoutMs", 2000)

local function isNudge(moderationDetail): boolean -- 1 equivalent call inferred from this helper
	local punishmentTypeDescription = moderationDetail.punishmentTypeDescription
	return type(punishmentTypeDescription) == "string"
		and string.find(punishmentTypeDescription:lower(), "nudge", 1, true) ~= nil
end

local function expectsAcknowledgement(moderationDetail): boolean -- 1 equivalent call inferred from this helper
	local interventionId = moderationDetail.interventionId
	return moderationDetail.acknowledgeable == true and type(interventionId) == "string" and interventionId ~= ""
end

local function runUnlessFeatureRestricted(abuseVector, data)
	local flag = false
	local done = false
	local thread

	local function setPhase(phase: string) -- 4 equivalent calls inferred from this helper
		if data.onPhaseChanged then
			data.onPhaseChanged(phase)
		end
	end

	local function settle() -- 3 equivalent calls inferred from this helper
		if done then
			return
		end
		done = true
		setPhase("Settled") -- inferred equivalent call
	end

	local function proceed(p: string) -- 4 equivalent calls inferred from this helper
		if flag then
			return
		end
		flag = true
		task.spawn(function()
			data.onProceed(p)
		end)
	end

	local function restrict(p: string) -- 3 equivalent calls inferred from this helper
		if flag then
			return
		end
		flag = true
		local onRestricted = data.onRestricted
		if onRestricted then
			task.spawn(function()
				onRestricted(p)
			end)
		end
	end

	local function failOpen() -- 4 equivalent calls inferred from this helper
		settle() -- inferred equivalent call
		proceed("CheckFailed") -- inferred equivalent call
	end

	local function showDialog(moderationDetail)
		local nudge = isNudge(moderationDetail) -- inferred equivalent call
		local v = nudge and expectsAcknowledgement(moderationDetail) -- inferred equivalent call
		local flag = false
		local v2 = false
		local kind

		local function evaluate()
			if not flag then
				return
			end
			if v2 and v and kind == nil then
				setPhase("Acknowledging") -- inferred equivalent call
				return
			end
			settle() -- inferred equivalent call

			if not nudge then
				restrict("ActiveRestriction") -- inferred equivalent call
			elseif kind == "Succeeded" then
				proceed("Nudged") -- inferred equivalent call
			elseif kind == "Failed" then
				restrict("NudgeAcknowledgementFailed") -- inferred equivalent call
			elseif v2 then
				proceed("Nudged") -- inferred equivalent call
			else
				restrict("NudgeDismissedUnacknowledged") -- inferred equivalent call
			end
		end

		local clone = table.clone(data.dialogOptions or {})
		local onAcknowledgementSuccess = clone.onAcknowledgementSuccess
		local onAcknowledgementFailure = clone.onAcknowledgementFailure
		function clone.onAcknowledgementSuccess()
			kind = "Succeeded"
			evaluate()
			if onAcknowledgementSuccess then
				onAcknowledgementSuccess()
			end
		end
		function clone.onAcknowledgementFailure()
			kind = "Failed"
			evaluate()
			if onAcknowledgementFailure then
				onAcknowledgementFailure()
			end
		end

		local flag2 = false

		local success, result = pcall(function()
			featureRestrictionDisplayDirectSignal:fire({
				abuseVector = abuseVector,
				moderationDetail = moderationDetail,
				options = clone,
				onHandled = function()
					flag2 = true
				end,
				onClosed = function(flag3: boolean)
					if flag then
						return
					end
					flag = true
					v2 = flag3
					evaluate()
				end,
			})
		end)
		if not success then
			warn(`runUnlessFeatureRestricted: a listener failed while showing the dialog: {result}`)
		end

		if not flag2 then
			failOpen() -- inferred equivalent call
			return
		end
		setPhase("ShowingDialog") -- inferred equivalent call

		evaluate()
	end

	setPhase("Checking") -- inferred equivalent call

	local flag2 = false
	local moderationDetail = GetModerationDetail({ abuseVector = abuseVector })

	thread = task.delay(data.timeoutSeconds or defineFastInt / 1000, function()
		thread = nil
		if flag2 then
			return
		end
		flag2 = true
		moderationDetail:cancel()
		failOpen() -- inferred equivalent call
	end)

	local function finishCheck(): boolean -- 2 equivalent calls inferred from this helper
		if flag2 then
			return false
		end
		flag2 = true
		if thread then
			task.cancel(thread)
			thread = nil
		end
		return true
	end

	moderationDetail:andThen(function(items)
		if not finishCheck() then -- inferred equivalent call
			return
		end
		if items == nil or type(items) == "table" and next(items) == nil then
			settle() -- inferred equivalent call
			proceed("Clear") -- inferred equivalent call
		elseif type(items) ~= "table" then
			failOpen() -- inferred equivalent call
		else
			showDialog(items)
		end
	end, function()
		if finishCheck() then -- inferred equivalent call
			failOpen() -- inferred equivalent call
		end
	end)
end

return runUnlessFeatureRestricted