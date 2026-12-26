local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local HttpClient = require(parent.HttpClient)
local CreatorApiHttp = require(parent.DataHydration.CreatorApiHttp)
local FFlagBuildExperienceManageDevProduct = require(BuildExperience.Flags.FFlagBuildExperienceManageDevProduct)
local FFlagBuildExperienceMonetizationNativeUI = require(BuildExperience.Flags.FFlagBuildExperienceMonetizationNativeUI)
local v = FFlagBuildExperienceManageDevProduct or FFlagBuildExperienceMonetizationNativeUI

local function getHeader(headers, text: string)
	if headers == nil then
		return nil
	end
	for text2, header in headers do
		if string.lower(text2) == string.lower(text) then
			return header
		end
	end
	return nil
end

local function getCsrfToken(p) -- 2 equivalent calls inferred from this helper
	return getHeader(p.headers, "x-csrf-token")
end

local function withoutQuery(url: string) -- 3 equivalent calls inferred from this helper
	return string.match(url, "^[^?]+") or url
end

local function getRequestId(text) -- 1 equivalent call inferred from this helper
	return getHeader(text.headers, "x-request-id") or getHeader(text.headers, "x-correlation-id")
end

local function getResponseCode(text) -- 1 equivalent call inferred from this helper
	if typeof(text) == "table" then
		return text.statusCode
	end
	return tonumber(string.match(text, "status:%s*(%d%d%d)")) or tonumber(string.match(text, "HTTP%s+(%d%d%d)"))
end

local function classifyStartFailure(result): string
	local text = string.lower(tostring(result))
	if string.find(text, "x-api-key", 1, true) then
		return "missing-open-cloud-api-key"
	end
	if string.find(text, "accept", 1, true) and string.find(text, "header", 1, true) then
		return "restricted-accept-header"
	end
	return "request-start-failure"
end

local function emit(p, message: string, flag: boolean?) -- 2 equivalent calls inferred from this helper
	local log = if p ~= nil then p.log else nil
	if log ~= nil then
		pcall(log, message)
	elseif v and flag then
		warn(message)
	end
end

local function reportRequestStart(p, data, depth: number) -- 1 equivalent call inferred from this helper
	local label = if p ~= nil and p.label ~= nil then p.label else "DeveloperProduct"
	local header = getHeader(data.headers, "content-type") or "<none>"

	local text = `[{label}] request transport=RequestInternal method={data.method} url={withoutQuery(data.url)} contentType={header} retryCount={depth}` -- inferred equivalent call
	local log = if p ~= nil then p.log else nil
	if log ~= nil then
		pcall(log, text)
	end
end

local function reportResponse(p, data, depth: number, flag: boolean, text, flag2: boolean)
	local label = if p ~= nil and p.label ~= nil then p.label else "DeveloperProduct"
	local responseCode = getResponseCode(text) -- inferred equivalent call
	local requestId = if typeof(text) == "table" then getRequestId(text) else nil -- inferred equivalent call
	local hasCsrfToken = typeof(text) == "table" and getCsrfToken(text) ~= nil -- inferred equivalent call

	emit( -- inferred equivalent call
		p,
		`[{label}] response transport=RequestInternal method={data.method} url={withoutQuery(data.url)} responseCode={tostring(responseCode)} requestId={requestId or "none"} csrfTokenPresent={tostring(hasCsrfToken)} retryCount={depth} willRetry={tostring(flag2)} transportSuccess={tostring(flag)}`, -- inferred equivalent call
		not flag or responseCode == nil or responseCode >= 400
	)
end

local function reportStartFailure(p, data, depth: number, result) -- 1 equivalent call inferred from this helper
	local label = if p ~= nil and p.label ~= nil then p.label else "DeveloperProduct"

	emit( -- inferred equivalent call
		p,
		`[{label}] request transport=RequestInternal method={data.method} url={withoutQuery(data.url)} retryCount={depth} startFailure={classifyStartFailure(
			result
		)}`, -- inferred equivalent call
		true
	)
end

local function withCsrfRetry(withoutRestrictedAcceptHeader, p) -- 1 equivalent call inferred from this helper
	return {
		request = function(data, callback)
			local flag = false
			local list = {}

			local function startAttempt(data, depth: number)
				reportRequestStart(p, data, depth) -- inferred equivalent call
				local flag2 = false
				local success, result = pcall(withoutRestrictedAcceptHeader.request, data, function(p2, text)
					flag2 = true
					if flag then
						return
					end

					local csrfToken
					if p2 and typeof(text) == "table" and depth == 0 then
						csrfToken = getCsrfToken(text) -- inferred equivalent call
					end

					local v
					if p2 and typeof(text) == "table" then
						v = text.statusCode == 403 and csrfToken ~= nil
					else
						v = false
					end

					reportResponse(p, data, depth, p2, text, v)

					if v then
						local headers = {}
						if data.headers ~= nil then
							for k, header in data.headers do
								headers[k] = header
							end
						end
						headers["x-csrf-token"] = csrfToken
						startAttempt({
							url = data.url,
							method = data.method,
							headers = headers,
							body = data.body,
							onMessage = data.onMessage,
							priority = data.priority,
						}, depth + 1)
						return
					end

					callback(p2, text)
				end)
				if not success then
					if not flag2 then
						reportStartFailure(p, data, depth, result) -- inferred equivalent call
					end
					error(result, 0)
				end
				table.insert(list, result)
			end

			startAttempt(data, 0)

			return function()
				if flag then
					return
				end
				flag = true
				for _, item in list do
					item()
				end
			end
		end,
	}
end

local function createManageDevProductNetwork(player, p)
	return withCsrfRetry(CreatorApiHttp.withoutRestrictedAcceptHeader(player), p) -- inferred equivalent call
end

return createManageDevProductNetwork