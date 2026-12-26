local parent = script:FindFirstAncestor("HttpRequest").Parent
local Cryo = require(parent.Cryo)

local HttpService = game:GetService("HttpService")

local StatusCode = require(script.Parent.StatusCode)
local HttpSession = require(script.Parent.HttpSession)
local HttpResponse = require(script.Parent.HttpResponse)

local statusCodeSet = {
	[StatusCode.REQUEST_TIMEOUT] = true,
	[StatusCode.SERVICE_UNAVAILABLE] = true,
	[StatusCode.GATEWAY_TIMEOUT] = true,
}

local HttpRequest = {}
HttpRequest.__index = HttpRequest

function HttpRequest.new(options, url, requestMethod, options2)
	options = options or {}
	options2 = options2 or {}

	local self = {
		resolve = nil,
		reject = nil,
		retryCount = 0,
		httpRequest = nil,
		canceled = false,
		requestFunction = options.requestFunction,
		postRequestFunction = options.postRequestFunction,
		url = url,
		requestMethod = requestMethod,
		options = Cryo.Dictionary.join(options.defaultOptions or {}, options2),
		waitImpl = options.waitImpl or delay,
		maxRetryCount = options.maxRetryCount or 4,
		maxWaitTime = options.maxWaitTime or 16,
		session = HttpSession.currentSession(),
	}

	setmetatable(self, HttpRequest)
	return self
end

function HttpRequest:start(resolve, reject)
	self.resolve = resolve
	self.reject = reject
	self:makeRequest()
end

function HttpRequest:processResponse(data)
	local success, result = pcall(HttpService.JSONDecode, HttpService, data.Body)

	if success then
		if self.postRequestFunction then
			pcall(self.postRequestFunction, data, {
				url = self.url,
				requestMethod = self.requestMethod,
				options = self.options,
				retryCount = self.retryCount,
			})
		end

		self.resolve(HttpResponse.success(data.StatusCode, result))
	else
		self.reject(HttpResponse.error(Enum.HttpError.OK))
	end
end

function HttpRequest:retry(err, p: number?)
	self.retryCount += 1
	if self.retryCount > self.maxRetryCount then
		self.reject(err)
		return
	end

	self:wait(p or math.pow(2, self.retryCount))
end

function HttpRequest:wait(seconds)
	self.waitImpl(seconds, function()
		self:makeRequest()
	end)
end

function HttpRequest:makeRequest()
	if self.canceled then
		return
	end
	self.httpRequest = self.requestFunction(self.url, self.requestMethod, self.options)
	self.httpRequest:Start(function(flag, data)
		if self.session ~= HttpSession.currentSession() then
			warn("Http request aborted", self.url)
			return
		end

		if flag then
			if data.StatusCode >= 200 and data.StatusCode < 400 then
				self:processResponse(data)
			elseif statusCodeSet[data.StatusCode] then
				self:retry(data)
			elseif data.StatusCode == StatusCode.TOO_MANY_REQUESTS and data.Headers["Retry-After"] then
				local retryAfter = tonumber(data.Headers["Retry-After"])
				if retryAfter ~= nil and retryAfter <= self.maxWaitTime then
					self:retry(data, retryAfter)
				else
					self.reject(data)
				end
			else
				self.reject(data)
			end
		elseif not self.canceled then
			self:retry(HttpResponse.error(data.HttpError))
		end
	end)
end

function HttpRequest:cancel()
	self.canceled = true
	self.reject(HttpResponse.error(Enum.HttpError.Aborted))
	if self.httpRequest then
		self.httpRequest:Cancel()
	end
end

return HttpRequest