local IdentityVerification = script:FindFirstAncestor("IdentityVerification")
local parent = IdentityVerification.Parent

local React = require(parent.React)
local Promise = require(parent.Promise)

local IDVApiProvider = require(script.Parent.Parent.Utils.IDVApiProvider)
local Enums = require(script.Parent.Parent.Common.Enums)
local IDVSessionStatusEnum = Enums.IDVSessionStatusEnum
local IDVSessionErrorEnum = Enums.IDVSessionErrorEnum

local GetFIntIDVPollDelay = require(script.Parent.Parent.Flags.GetFIntIDVPollDelay)
local GetFIntIDVMaxRetries = require(script.Parent.Parent.Flags.GetFIntIDVMaxRetries)

local GetFFlagIDVGuardStartPollingAfterUnmount = require(script.Parent.Parent.Flags.GetFFlagIDVGuardStartPollingAfterUnmount)

local fIntIDVPollDelay = GetFIntIDVPollDelay()
local fIntIDVMaxRetries = GetFIntIDVMaxRetries()
local fFlagIDVGuardStartPollingAfterUnmount = GetFFlagIDVGuardStartPollingAfterUnmount()

local function isFailure(sessionStatus: number): boolean -- 1 equivalent call inferred from this helper
	return sessionStatus == IDVSessionStatusEnum.RequiresManualReview
		or sessionStatus == IDVSessionStatusEnum.RequiresRetry
		or sessionStatus == IDVSessionStatusEnum.Expired
end

local function usePollIDVStatus(data)
	local retries = data.retries or fIntIDVMaxRetries
	local delay = data.delay or fIntIDVPollDelay

	local onStatusUpdate = data.onStatusUpdate

	local callback
	callback = React.useCallback(function(p: string, retriesLeft: number, callback2, callback3)
		if retriesLeft == 0 then
			callback3({ sessionStatus = IDVSessionStatusEnum.Expired })
			return
		end

		IDVApiProvider.getVerifiedStatus(p)
			:andThen(function(data)
				local isVerified = data.isVerified
				local sessionStatus = data.sessionStatus
				local sessionErrorCode = data.sessionErrorCode
				local ageEstimationNextStep = data.ageEstimationNextStep

				if onStatusUpdate then
					onStatusUpdate({ sessionStatus = sessionStatus, retriesLeft = retriesLeft })
				end

				if isVerified and sessionStatus == IDVSessionStatusEnum.Stored then
					if sessionErrorCode == IDVSessionErrorEnum.UnknownError and ageEstimationNextStep == nil then
						return callback3({ sessionStatus = IDVSessionStatusEnum.Failure })
					end
					return callback2()
				elseif isFailure(sessionStatus) then -- inferred equivalent call
					callback3({ sessionStatus = sessionStatus })
				else
					task.spawn(function()
						task.wait(delay)
						if callback then
							callback(p, retriesLeft - 1, callback2, callback3)
						end
					end)
				end
			end)
			:catch(function(_)
				callback3({ sessionStatus = IDVSessionStatusEnum.RequiresRetry })
			end)
	end, { delay, onStatusUpdate })

	return React.useCallback(function(p)
		return Promise.new(function(resolve, reject)
			if fFlagIDVGuardStartPollingAfterUnmount then
				if callback then
					callback(p, retries, resolve, reject)
				else
					resolve()
				end
			else
				callback(p, retries, resolve, reject)
			end
		end)
	end, { callback, retries }), (React.useCallback(function()
		callback = nil
	end, {}))
end

return usePollIDVStatus