local DsnUtils = require(script.Parent.DsnUtils)

local RobloxTransport = {}
RobloxTransport.__index = RobloxTransport

function RobloxTransport.new(_, value: string, httpServiceImpl)
	local dsn, v = DsnUtils.parse_dsn(value or "")
	if not dsn then
		error("Invalid DSN: " .. (v or "Unknown error"))
	end

	return setmetatable({
		httpServiceImpl = httpServiceImpl,
		dsn = dsn,
		endpoint = DsnUtils.build_ingest_url(dsn),
		headers = {
			["X-Sentry-Auth"] = DsnUtils.build_auth_header(dsn),
		},
	}, RobloxTransport)
end

function RobloxTransport:send(value, callback)
	local body = self.httpServiceImpl:JSONEncode(value)

	local success, result = pcall(function()
		local internal = self.httpServiceImpl:RequestInternal({
			Url = self.endpoint,
			Method = "POST",
			Headers = self.headers,
			Body = body,
		})

		internal:Start(function(flag, body)
			if callback then
				if flag then
					local v = {
						error = nil,
						body = body,
					}
					callback(true, v)
				else
					local v = {
						error = "HTTP request failed: " .. tostring(body),
						body = nil,
					}
					callback(false, v)
				end
			end
		end)
	end)

	if not success and callback then
		local v = {
			error = "Failed to create HTTP request: " .. tostring(result),
			body = nil,
		}
		callback(false, v)
	end
end

function RobloxTransport:send_attachments(event_id: string, list, callback)
	local httpServiceImpl = self.httpServiceImpl

	if not event_id or #list == 0 then
		if callback then
			local options = {
				error = "eventId and attachments are required",
				body = nil,
			}
			callback(false, options)
		end
		return
	end

	local json = httpServiceImpl:JSONEncode({
		event_id = event_id,
		sent_at = os.date("!%Y-%m-%dT%H:%M:%SZ"),
	})

	local list2 = { json }

	for _, item in ipairs(list) do
		local httpServiceImplJson = httpServiceImpl:JSONEncode({
			type = "attachment",
			length = string.len(item.data),
			filename = item.filename,
			content_type = item.content_type or "application/octet-stream",
		})
		table.insert(list2, httpServiceImplJson)
		table.insert(list2, item.data)
	end

	local body = table.concat(list2, "\n")
	local envelopeUrl = DsnUtils.build_envelope_url(self.dsn)

	local success, result = pcall(function()
		local internal = httpServiceImpl:RequestInternal({
			Url = envelopeUrl,
			Method = "POST",
			Headers = self.headers,
			Body = body,
		})

		internal:Start(function(flag, body)
			if callback then
				if flag then
					local v = {
						error = nil,
						body = body,
					}
					callback(true, v)
				else
					local v = {
						error = "HTTP request failed: " .. tostring(body),
						body = nil,
					}
					callback(false, v)
				end
			end
		end)
	end)

	if not success and callback then
		local v = {
			error = "Failed to create HTTP request: " .. tostring(result),
			body = nil,
		}
		callback(false, v)
	end
end

return RobloxTransport