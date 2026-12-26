local RobloxTransport = require(script.Parent.RobloxTransport)
local Version = require(script.Parent.Version)
local RunService = game:GetService("RunService")

local isStudio = RunService:IsStudio()

local function isBundled(): boolean -- 1 equivalent call inferred from this helper
	return type(_G.LUAUWEAVE_BUNDLED_FILE_PATH) == "string"
end

local function isTableEmpty(extra): boolean -- 2 equivalent calls inferred from this helper
	return next(extra) == nil
end

local function parseJSON(httpService, json: string) -- 1 equivalent call inferred from this helper
	if type(json) ~= "string" then
		return nil, "Input is not a string"
	end

	local success, result = pcall(function()
		return httpService:JSONDecode(json)
	end)

	if success then
		return result, nil
	end
	return nil, tostring(result)
end

local function createCallbackWithEventId(httpService, callback) -- 3 equivalent calls inferred from this helper
	if not callback then
		return nil
	end

	return function(flag: boolean, p)
		local id
		local v

		if flag and p and p.body then
			if type(p.body) == "table" and p.body.Body then
				local json = parseJSON(httpService, p.body.Body) -- inferred equivalent call
				if json and json.id then
					id = json.id
				end
			end
			v = p
		elseif p then
			v = p
		end

		callback(flag, v, id)
	end
end

local SentrySdk = {}
SentrySdk.__index = SentrySdk

function SentrySdk:new(config, httpService)
	if not config.dsn then
		error("DSN is required")
	end

	return setmetatable({
		transport = RobloxTransport:new(config.dsn, httpService),
		httpService = httpService,
		user = nil,
		tags = {},
		extra = {},
		breadcrumbs = {},
		config = config,
	}, SentrySdk)
end

function SentrySdk:_buildDebugMeta()
	local LUAUWEAVE_SENTRY_DEBUG_IDS = _G.LUAUWEAVE_SENTRY_DEBUG_IDS

	if type(LUAUWEAVE_SENTRY_DEBUG_IDS) ~= "table" then
		return nil
	end

	local images = {}
	for code_file, debug_id in LUAUWEAVE_SENTRY_DEBUG_IDS do
		table.insert(images, {
			type = "sourcemap",
			code_file = code_file,
			debug_id = debug_id,
		})
	end

	if #images == 0 then
		return nil
	end

	return { images = images }
end

function SentrySdk:capture_message(message: string, level: string?, callback, breadcrumbs)
	local v = {
		message = { message = message },
		level = level or "info",

		timestamp = os.time(),
		environment = self.config.environment or "production",
		release = self.config.release or "unknown",
		platform = "roblox",
		sdk = {
			name = "sentry.lua",
			version = Version.SDK_VERSION,
		},
		server_name = "roblox-server",
		user = self.user,
		tags = self.tags,
		extra = if isTableEmpty(self.extra) then nil else self.extra, -- inferred equivalent call
		breadcrumbs = breadcrumbs or self.breadcrumbs,
		contexts = {
			roblox = {
				version = Version.SDK_VERSION,
				place_id = tostring(game.PlaceId),
				job_id = game.JobId or "unknown",
			},
		},
	}

	local callbackWithEventId = createCallbackWithEventId(self.httpService, callback) -- inferred equivalent call

	self.transport:send(v, callbackWithEventId)
end

function SentrySdk:capture_exception(
	data,
	value: string?,
	contexts,
	threads,
	callback,
	breadcrumbs,
	timestamp: number?,
	tags
)
	local level = value or "error"

	local contexts2 = {
		roblox = {
			version = Version.SDK_VERSION,
			place_id = tostring(game.PlaceId),
			job_id = game.JobId or "unknown",
		},
	}

	if contexts then
		for k, context in pairs(contexts) do
			contexts2[k] = context
		end
	end

	local state = {
		type = data.type or "RobloxError",
		value = data.message or tostring(data),
	}

	if data.stacktrace and data.stacktrace.frames and #data.stacktrace.frames > 0 then
		state.stacktrace = data.stacktrace
		if isBundled() then -- inferred equivalent call
			for _, frame in data.stacktrace.frames do
				frame.platform = "javascript"
			end
		end
	end

	local exception = {
		values = { state },
	}

	if isStudio then
		print("🔍 Exception structure:", exception)
	end

	local state2 = {
		exception = exception,
		level = level,
		timestamp = timestamp or os.time(),
		environment = self.config.environment or "production",
		release = self.config.release or "unknown",
		platform = "roblox",
		sdk = {
			name = "sentry.lua",
			version = Version.SDK_VERSION,
		},
		server_name = "roblox-server",
		user = self.user,
		tags = self.tags,
		extra = if isTableEmpty(self.extra) then nil else self.extra, -- inferred equivalent call
		breadcrumbs = breadcrumbs or self.breadcrumbs,
		contexts = contexts2,
	}

	if tags then
		state2.tags = table.clone(self.tags)
		for k, tag in tags do
			state2.tags[k] = tag
		end
	end

	if threads then
		state2.threads = threads
	end

	state2.debug_meta = self:_buildDebugMeta()

	local callbackWithEventId = createCallbackWithEventId(self.httpService, callback) -- inferred equivalent call

	self.transport:send(state2, callbackWithEventId)
end

function SentrySdk:send_event_with_attachments(p: string, list, callback)
	if not p or #list == 0 then
		if callback then
			callback(false, { error = "eventId and attachments are required" }, nil)
		end
		return
	end

	local callbackWithEventId = createCallbackWithEventId(self.httpService, callback) -- inferred equivalent call

	self.transport:send_attachments(p, list, callbackWithEventId)
end

function SentrySdk:set_user(user)
	self.user = user
end

function SentrySdk:set_tag(key: string, tag)
	self.tags[key] = tostring(tag)
end

function SentrySdk:set_extra(key: string, p)
	self.extra[key] = p
end

function SentrySdk:add_breadcrumb(breadcrumb)
	breadcrumb.timestamp = os.time()
	table.insert(self.breadcrumbs, breadcrumb)

	if #self.breadcrumbs > 50 then
		table.remove(self.breadcrumbs, 1)
	end
end

return SentrySdk