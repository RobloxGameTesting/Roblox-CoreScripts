local PioneerUtils = script:FindFirstAncestor("PioneerUtils")
local parent = PioneerUtils.Parent

local Fetch = require(parent.Fetch)
local fetch = Fetch.fetch
local Response = Fetch.Response
local Promise = require(parent.Promise)
local Url = require(parent.Http).Url
local PioneerLeaveReason = require(PioneerUtils.PioneerLeaveReason)
local isPioneerLaunch = require(PioneerUtils.isPioneerLaunch)
local leaveExperience = require(PioneerUtils.leaveExperience)

local text = string.format("%s/users/authenticated/app-launch-info", Url.USERS_URL)

local function fetchIsConfirmedThirteenPlus() -- 1 equivalent call inferred from this helper
	return Promise.new(function(resolve)
		local result = fetch(text, { method = "GET" }):catch(function()
			return Response.error()
		end)
			:expect()

		if not result.ok then
			resolve(false)
			return
		end

		local result2 = result:json()
			:catch(function()
				return nil
			end)
			:expect()

		resolve(typeof(result2) == "table" and typeof(result2.ageBracket) == "number" and result2.ageBracket ~= 1)
	end)
end

local function maybeLeavePioneerOnFaeDownAge(flag: boolean, callback)
	local function stay() -- 3 equivalent calls inferred from this helper
		if callback then
			callback()
		end
	end

	if not isPioneerLaunch() then
		stay() -- inferred equivalent call
		return
	end

	if not flag then
		stay() -- inferred equivalent call
		return
	end

	return fetchIsConfirmedThirteenPlus():andThen(function(flag): boolean -- inferred equivalent call
		if flag then
			stay() -- inferred equivalent call
		else
			leaveExperience(PioneerLeaveReason.AccountUnder13)
		end
		return not flag
	end)
end

return maybeLeavePioneerOnFaeDownAge