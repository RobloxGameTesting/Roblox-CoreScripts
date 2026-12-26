local parent = script:FindFirstAncestor("ScreenTime").Parent
local Url = require(parent.Http).Url
local UrlBuilder = require(parent.UrlBuilder).UrlBuilder
local Logging = require(parent.AppCommonLib).Logging
local ArgCheck = require(parent.ArgCheck)

local _ = {
	GET_INSTRUCTIONS = "timed-entertainment-allowance/v1/instructions",
	REPORT_EXECUTION = "timed-entertainment-allowance/v1/reportExecute",
}

local config = {
	GET_INSTRUCTIONS = {
		errorCode = "number",
		instructions = "table",
	},
	INSTRUCTION = {
		type = "number",
		instructionName = "string",
		serialId = "string",
		title = "string",
		message = "string",
		url = "string",
		modalType = "number",
		data = "string",
	},
	REPORT_EXECUTION = { errorCode = "number" },
}

local url = UrlBuilder.new({
	base = Url.APIS_URL,
	path = "timed-entertainment-allowance/v1/instructions",
})()

local url2 = UrlBuilder.new({
	base = Url.APIS_URL,
	path = "timed-entertainment-allowance/v1/reportExecute",
})()

local url3 = UrlBuilder.new({
	base = Url.AUTH_URL,
	path = "v1/logout",
})()

local function checkFormat(items, dict)
	for k, item in pairs(items) do
		assert(dict[k] ~= nil, "Missing key")
		assert(type(dict[k]) == item, "Wrong type")
	end
end

local HttpRequests = { httpService = nil }

function HttpRequests.new(p, httpService)
	ArgCheck.isNotNil(httpService, "httpService")
	local self = { httpService = httpService }
	setmetatable(self, p)
	p.__index = p
	return self
end

function HttpRequests:getInstructions(callback)
	ArgCheck.isNotNil(self.httpService, "httpService")
	ArgCheck.isNotNil(callback, "callback")
	local internal = self.httpService:RequestInternal({
		Url = url,
		Method = "GET",
	})
	internal:Start(function(flag, p)
		local flag2 = false
		local instructions = {}
		local success, v

		if not flag then
			success = false
			v = "Connection error"
		elseif p.StatusCode == 401 then
			success = false
			flag2 = true
			v = "Unauthorized"
		elseif p.StatusCode < 200 or p.StatusCode >= 400 then
			success = false
			v = "Status code: " .. p.StatusCode
		else
			success, v = pcall(function()
				local decoded = self.httpService:JSONDecode(p.Body)
				checkFormat(config.GET_INSTRUCTIONS, decoded)
				assert(decoded.errorCode == 0, "Error code is not 0")
				for _, instruction in ipairs(decoded.instructions) do
					checkFormat(config.INSTRUCTION, instruction)
				end
				instructions = decoded.instructions
			end)
		end
		if not success then
			Logging.warn("HttpRequests" .. " getInstructions failed: " .. url .. ", " .. v)
		end
		callback(success, flag2, instructions)
	end)
end

function HttpRequests:reportExecution(instructionName, serialId, callback)
	ArgCheck.isNotNil(self.httpService, "httpService")

	local execTime = os.date("%Y-%m-%dT%H:%M:%SZ")
	local body = self.httpService:JSONEncode({
		instructionName = instructionName,
		serialId = serialId,
		execTime = execTime,
	})
	local internal = self.httpService:RequestInternal({
		Url = url2,
		Method = "POST",
		Headers = { ["Content-Type"] = "application/json" },
		Body = body,
	})
	internal:Start(function(flag, p)
		local success, v

		if not flag then
			success = false
			v = "Connection error"
		elseif p.StatusCode < 200 and p.StatusCode >= 400 then
			success = false
			v = "Status code: " .. p.StatusCode
		else
			success, v = pcall(function()
				local decoded = self.httpService:JSONDecode(p.Body)
				checkFormat(config.REPORT_EXECUTION, decoded)
				assert(decoded.errorCode == 0, "Error code is not 0")
			end)
		end
		if not success then
			Logging.warn("HttpRequests" .. " reportExecution failed: " .. url2 .. ", " .. v)
		end
		if callback ~= nil then
			callback(success)
		end
	end)
end

function HttpRequests:logout()
	ArgCheck.isNotNil(self.httpService, "httpService")
	local internal = self.httpService:RequestInternal({
		Url = url3,
		Method = "POST",
		Headers = { ["Content-Type"] = "application/json" },
		Body = "",
	})
	pcall(function()
		internal:Start(function(_, _) end)
	end)
end

return HttpRequests