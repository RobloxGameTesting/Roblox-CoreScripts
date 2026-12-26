local RunService = game:GetService("RunService")

local VrCommon = script:FindFirstAncestor("VrCommon")
local parent = VrCommon.Parent
local parent2 = script.Parent

local LinkingProtocol = require(parent.LinkingProtocol).LinkingProtocol
local LuauPolyfill = require(parent.LuauPolyfill)
local Promise = require(parent.Promise)

local WebTaskCounters = require(parent2.WebTaskCounters)
local WebTaskPage = require(parent2.WebTaskPage)
local buildLoginRedirectUrl = require(parent2.buildLoginRedirectUrl)
local buildWebTaskUri = require(parent2.buildWebTaskUri)
local fetchAuthTicket = require(parent2.fetchAuthTicket)
local getLocalUserId = require(parent2.getLocalUserId)
local isAvailable = require(parent2.isAvailable)

local sourceSet = { VRSettings = true }

local currentValue

local function isStudio(): boolean
	return RunService:IsStudio()
end

local v = {}

local function isTimeout(p): boolean -- 2 equivalent calls inferred from this helper
	return p == v
end

local function withTimeout(promise, seconds: number, delay)
	return Promise.race({
		promise,
		delay(seconds):andThen(function()
			return Promise.reject(v)
		end),
	})
end

local function openWebTask(p, p2, data)
	if currentValue ~= nil then
		return Promise.resolve("Ignored")
	end

	local v = data and data.counters or WebTaskCounters.default
	local userId = data and data.getUserId or getLocalUserId
	local source = if p2 and sourceSet[p2.source] then p2.source else "Unknown"
	local returnPath = WebTaskPage.getReturnPath(p)
	local v2 = if returnPath then p else "Unknown"
	v.track("Requested", source, v2)

	local function fail(message): string -- 9 equivalent calls inferred from this helper
		v.track("Failed", source, v2, message)
		return "Failed"
	end

	if returnPath == nil then
		return Promise.resolve(fail("UnknownPage")) -- inferred equivalent call
	end

	if not (data and data.isAvailable or isAvailable)() then
		return Promise.resolve(fail("Unavailable")) -- inferred equivalent call
	end

	if (data and data.isStudio or isStudio)() then
		return Promise.resolve(fail("Studio")) -- inferred equivalent call
	end
	local result = userId()
	if result == nil then
		return Promise.resolve(fail("NoUser")) -- inferred equivalent call
	end

	local v3 = data and data.linking or LinkingProtocol.default
	local fetchAuthTicket2 = data and data.fetchAuthTicket or fetchAuthTicket
	local v4 = {}
	currentValue = v4

	local flag = false
	local function release() -- 2 equivalent calls inferred from this helper
		if not flag and currentValue == v4 then
			currentValue = nil
		end
	end
	local function releaseAfterNativeOpen()
		flag = false
		release() -- inferred equivalent call
	end

	local delay = data and data.delay or Promise.delay
	local promise = withTimeout(Promise.try(fetchAuthTicket2), 10, delay)
		:andThen(function(p3: string)
			if userId() ~= result then
				return fail("UserChanged") -- inferred equivalent call
			end
			local webTaskUri = buildWebTaskUri(buildLoginRedirectUrl(returnPath, p3, result))
			flag = true
			local promise = Promise.try(function()
				return v3:openURL(webTaskUri)
			end)

			promise:finally(releaseAfterNativeOpen)
			delay(60):andThen(releaseAfterNativeOpen)
			return withTimeout(promise, 10, delay):andThen(function(flag2: boolean)
				flag = false
				if flag2 ~= true then
					return fail("OpenFailed") -- inferred equivalent call
				end
				v.track("Opened", source, p)
				return "Opened"
			end, function(err)
				if isTimeout(err) then -- inferred equivalent call
					v.track("OpenUnconfirmed", source, p)
					return "Ignored"
				end
				flag = false
				return fail("OpenFailed") -- inferred equivalent call
			end)
		end, function(err)
			return fail(isTimeout(err) and "Timeout" or "TicketFailed") -- inferred equivalent call
		end):catch(function()
		return fail("OpenFailed") -- inferred equivalent call
	end)
		:andThen(function(p: string): string
			release() -- inferred equivalent call

			return p
		end)

	promise:finally(release)
	return promise
end

return openWebTask