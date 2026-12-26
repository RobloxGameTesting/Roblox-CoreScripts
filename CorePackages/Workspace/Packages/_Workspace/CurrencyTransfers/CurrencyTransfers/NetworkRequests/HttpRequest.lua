local CurrencyTransfers = script:FindFirstAncestor("CurrencyTransfers")
local parent = CurrencyTransfers.Parent

local HttpService = game:GetService("HttpService")
local Promise = require(parent.Promise)
local ErrorTransferModel = require(CurrencyTransfers.Models.ErrorTransferModel)

local HttpRequest = {}
HttpRequest.__index = HttpRequest

function HttpRequest.new(http)
	local self = setmetatable({}, HttpRequest)
	self.http = http or game:GetService("HttpService")
	self.networkImpl = nil
	return self
end

function HttpRequest.fromNetworkImpl(networkImpl)
	local self = setmetatable({}, HttpRequest)
	self.http = nil
	self.networkImpl = networkImpl
	return self
end

local function rejectFromNetworkImpl(reject, p)
	local statusCode = p and p.StatusCode or 0
	local body = p and p.Body
	local v
	if type(body) == "table" then
		v = body
	elseif type(body) == "string" and body ~= "" then
		local success, result = pcall(HttpService.JSONDecode, HttpService, body)
		if success then
			v = result
		end
	end

	if v then
		reject(ErrorTransferModel.format(v))
	else
		reject({
			status = statusCode,
			body = body,
		})
	end
end

function HttpRequest:get(url)
	if self.networkImpl then
		return Promise.new(function(resolve, reject)
			local networkImpl = self.networkImpl(url, "GET", {
				headers = { Accept = "application/json" },
			})
			networkImpl:andThen(function(p)
				resolve(p.responseBody)
			end, function(err)
				rejectFromNetworkImpl(reject, err)
			end)
		end)
	end

	return Promise.new(function(resolve, reject)
		local internal = self.http:RequestInternal({
			Url = url,
			Method = "GET",
			Headers = { Accept = "application/json" },
		})

		internal:Start(function(_, p)
			if p.StatusCode == 200 then
				resolve(self.http:JSONDecode(p.Body))
			elseif p.StatusCode == 400 or p.StatusCode == 403 then
				local decoded
				if p.Body and p.Body ~= "" then
					decoded = self.http:JSONDecode(p.Body)
				end

				if decoded then
					local formatted = ErrorTransferModel.format(decoded)
					reject(formatted)
				else
					reject({
						status = p.StatusCode,
						body = p.Body,
					})
				end
			else
				reject({
					status = p.StatusCode,
					body = p.Body,
				})
			end
		end)
	end)
end

function HttpRequest:post(url, value)
	if self.networkImpl then
		return Promise.new(function(resolve, reject)
			local networkImpl = self.networkImpl(url, "POST", {
				headers = {
					["Content-Type"] = "application/json",
					Accept = "application/json",
				},
				postBody = HttpService:JSONEncode(value),
			})
			networkImpl:andThen(function(p)
				resolve(p.responseBody)
			end, function(err)
				rejectFromNetworkImpl(reject, err)
			end)
		end)
	end

	return Promise.new(function(resolve, reject)
		local internal = self.http:RequestInternal({
			Url = url,
			Method = "POST",
			Headers = {
				["Content-Type"] = "application/json",
				Accept = "application/json",
			},
			Body = self.http:JSONEncode(value),
		})

		internal:Start(function(_, p)
			if p.StatusCode == 200 then
				resolve(self.http:JSONDecode(p.Body))
			elseif p.StatusCode == 400 or p.StatusCode == 403 then
				local decoded
				if p.Body and p.Body ~= "" then
					decoded = self.http:JSONDecode(p.Body)
				end

				if decoded then
					local formatted = ErrorTransferModel.format(decoded)
					reject(formatted)
				else
					reject({
						status = p.StatusCode,
						body = p.Body,
					})
				end
			else
				reject({
					status = p.StatusCode,
					body = p.Body,
				})
			end
		end)
	end)
end

return HttpRequest