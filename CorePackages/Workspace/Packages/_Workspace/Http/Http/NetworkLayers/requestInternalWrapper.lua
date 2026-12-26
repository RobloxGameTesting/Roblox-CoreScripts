local HttpService = game:GetService("HttpService")
local Http = script:FindFirstAncestor("Http")
local parent = Http.Parent

local Promise = require(parent.Promise)
local NetworkProfiler = require(Http.NetworkProfiler)
local FFlagDisableLegacyReportToDiag = require(parent.SharedFlags.FFlagDisableLegacyReportToDiag)
local RequestTypes = require(Http.RequestTypes)
local StatusCodes = require(Http.StatusCodes)
local HttpCanceller = require(Http.NetworkLayers.HttpCanceller)

local GreenlistedEndpointsForLogging = require(Http.Logger.GreenlistedEndpointsForLogging)
local MrRouterHeaders = require(parent.MrRouterHeaders)

local defineFastFlag = game:DefineFastFlag("EnableRetryOnPrefetch401", false)

local None = Enum.HttpCachePolicy.None

local statusCodeSet = {
	[StatusCodes.REQUEST_TIMEOUT] = true,
	[StatusCodes.SERVICE_UNAVAILABLE] = true,
	[StatusCodes.GATEWAY_TIMEOUT] = true,
}

local class = {}
class.__index = class

local function parseResponseBody(data) -- 1 equivalent call inferred from this helper
	if data.StatusCode == StatusCodes.NO_CONTENT then
		return true, nil
	end
	local success, result = pcall(HttpService.JSONDecode, HttpService, data.Body)
	return success, result
end

function class.new(httpService, url: string, kind: string, data)
	local self = {
		resolve = nil,
		reject = nil,
		retryCount = 0,
		maxRetryCount = data and data.maxRetryCount or 4,
		httpRequest = nil,
		canceled = false,
		httpService = httpService,
		session = HttpCanceller.currentSession(),
	}

	self.internalOptions = {
		Url = url,
		Method = kind and kind or "GET",
		Body = data and data.postBody or nil,
		Timeout = data and data.timeout or 15000,
		CachePolicy = data and data.cachePolicy or None,
		Priority = data and data.priority or 0,
		Headers = data and data.headers or nil,
		RequestType = data and data.requestType or nil,
	}
	if
		(kind == "POST" or kind == "PATCH")
		and (self.internalOptions.Headers == nil or self.internalOptions.Headers["Content-Type"] == nil)
	then
		self.internalOptions.Headers = self.internalOptions.Headers or {}
		self.internalOptions.Headers["Content-Type"] = "application/json"
	end

	self.internalOptions.Headers = MrRouterHeaders.injectMrRouterHeaders(self.internalOptions.Headers)

	setmetatable(self, class)
	return self
end

function class:start(resolve, reject)
	self.resolve = resolve
	self.reject = reject
	self:makeRequest()
end

function class:processResponse(data)
	local responseBody, responseBody2 = parseResponseBody(data) -- inferred equivalent call
	if responseBody then
		if not FFlagDisableLegacyReportToDiag then
			NetworkProfiler:track({
				queued = data.Stats.DurationInQueue,
				nameLookup = data.Stats.DurationNameLookup,
				connect = data.Stats.DurationConnect,
				sslHandshake = data.Stats.DurationSSLHandshake,
				makeRequest = data.Stats.DurationMakeRequest,
				receiveResponse = data.Stats.DurationReceiveResponse,
			})
		end
		local responseTimeMs = data.Stats.RoundTripTime * 1000
		local responseSize = if data.Body and typeof(data.Body) == "string" then #data.Body else 0

		local v = {
			responseCode = data.StatusCode,
			requestUrl = self.internalOptions.Url,
			responseTimeMs = responseTimeMs,
			isJSONValid = true, responseBody2,
			responseBody = responseBody2,
			responseStats = data.Stats,
			responseSize = responseSize,
		}
		self.resolve(v)
		GreenlistedEndpointsForLogging.sendStatusCodeCounter(self.internalOptions.Url, data.StatusCode)
	else
		self.reject({ HttpError = Enum.HttpError.OK, isJSONValid = false })
	end
end

function class:retry(err, seconds)
	local flag = true

	if err.Stats and err.Stats.WasRequestRetried then
		flag = false
	end

	if flag then
		self.retryCount += 1
		if self.retryCount > self.maxRetryCount then
			flag = false
		end
	end

	if not flag then
		self.reject(err)
		return
	end

	if self.internalOptions.Headers == nil then
		self.internalOptions.Headers = {}
	end
	self.internalOptions.Headers["X-Retry-Attempt"] = tostring(self.retryCount)

	seconds = seconds or math.pow(2, self.retryCount)

	delay(seconds, function()
		self:makeRequest()
	end)
end

function class:makeRequest()
	if self.canceled then
		return
	end

	self.httpRequest = self.httpService:RequestInternal(self.internalOptions)

	self.httpRequest:Start(function(flag, data)
		if self.session ~= HttpCanceller.currentSession() then
			warn("Http request aborted", self.internalOptions.Url)
			return
		end
		if flag then
			if data.StatusCode >= 200 and data.StatusCode < 400 then
				self:processResponse(data)
			elseif
				statusCodeSet[data.StatusCode]
				or defineFastFlag and data.IsPrefetch and data.StatusCode == StatusCodes.UNAUTHORIZED
			then
				self:retry(data)
			elseif data.StatusCode == StatusCodes.TOO_MANY_REQUESTS and data.Headers["Retry-After"] then
				local retryAfter = tonumber(data.Headers["Retry-After"])
				if retryAfter ~= nil and retryAfter <= 16 then
					self:retry(data, retryAfter)
				else
					GreenlistedEndpointsForLogging.sendStatusCodeCounter(self.internalOptions.Url, data.StatusCode)
					self.reject(data)
				end
			else
				GreenlistedEndpointsForLogging.sendStatusCodeCounter(self.internalOptions.Url, data.StatusCode)

				self.reject(data)
			end
		elseif not self.canceled then
			self:retry({ HttpError = data.HttpError })
		end
	end)
end

function class:cancel()
	self.canceled = true
	self.reject({ HttpError = Enum.HttpError.Aborted })
	if self.httpRequest then
		self.httpRequest:Cancel()
	end
end

local function createRequestInternalWrapper(props)
	if not props then
		props = HttpService
	end

	local function makeRequest(url: string, p: string, data)
		local object = class.new(props, url, p, data)

		local promise = Promise.new(function(resolve, reject)
			object:start(resolve, reject)
		end)

		local function cancel()
			object:cancel()
		end

		return promise, cancel
	end

	return makeRequest
end

return createRequestInternalWrapper