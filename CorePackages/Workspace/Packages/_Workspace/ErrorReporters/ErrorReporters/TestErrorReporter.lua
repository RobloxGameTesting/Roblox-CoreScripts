local luau = require("@std/luau")
local fs = require("@std/fs")
local json = require("@std/json")
local net = require("@std/net")
local process = require("@std/process")

local function parentDir(text) -- 2 equivalent calls inferred from this helper
	return text:match("^(.*)/[^/]+$") or "."
end

local function isModuleDir(__path) -- 1 equivalent call inferred from this helper
	return fs.exists(__path .. "/init.lua") or fs.exists(__path .. "/init.luau")
end

local arg = process.args[1]
local match = arg:match("^(.*)/[^/]+$") or "."
local text = parentDir(match) -- inferred equivalent call
local path = parentDir(text) -- inferred equivalent call

local text2 = path .. "/sentry-sdk/src"

local SENTRY_DSN = process.args[2] or process.env.SENTRY_DSN
if not SENTRY_DSN or SENTRY_DSN == "" then
	print("ERROR: no DSN provided.")
	print('  lute TestErrorReporter.lua "<your-sentry-dsn>"')
	print("  or set SENTRY_DSN in the environment")
	process.exit(1)
end

for _, v in { match .. "/Sentry/SentryReporter.lua", text2 .. "/Client.lua" } do
	if not fs.exists(v) then
		print(`ERROR: cannot find {v}`)
		process.exit(1)
	end
end

local httpService = {}
function httpService:JSONEncode(p)
	return json.serialize(p)
end
function httpService:JSONDecode(p)
	return json.deserialize(p)
end
function httpService:RequestInternal(data)
	return {
		Start = function(_, callback)
			local success, result = pcall(function()
				return net.request(data.Url, {
					method = data.Method,
					headers = data.Headers,
					body = data.Body,
				})
			end)
			if success then
				callback(true, {
					Success = result.ok,
					StatusCode = result.status,
					Body = result.body,
					Headers = result.headers,
				})
			else
				callback(false, tostring(result))
			end
		end,
	}
end

local RunService = {
	renderStepped = {
		Connect = function()
			return {
				Disconnect = function() end,
			}
		end,
	},
}
function RunService:IsStudio(): boolean
	return false
end
function RunService:GetRobloxVersion(): string
	return "version-9.999.0.9999999"
end

local services = { HttpService = httpService, RunService = RunService }
local class = setmetatable({ PlaceId = 0, JobId = "lute-test-job" }, {})
function class:GetService(key)
	return services[key]
end
function class:DefineFastFlag(kind: string, p)
	if kind == "SentryReportBreadcrumbs" then
		return true
	end
	return p
end
function class:DefineFastInt(_, p)
	return p
end

local value = {
	Dictionary = {
		join = function(...)
			local result = {}
			for i = 1, select("#", ...) do
				local result2 = select(i, ...)
				if type(result2) == "table" then
					for k, v in pairs(result2) do
						result[k] = v
					end
				end
			end
			return result
		end,
	},
}

local object = setmetatable({}, {
	__index = function()
		return function()
			return function(): boolean
				return true
			end
		end
	end,
})

local v = {
	print = print,
	warn = print,
	error = error,
	assert = assert,
	pcall = pcall,
	xpcall = xpcall,
	type = type,
	typeof = typeof,
	tostring = tostring,
	tonumber = tonumber,
	next = next,
	pairs = pairs,
	ipairs = ipairs,
	select = select,
	unpack = unpack,
	setmetatable = setmetatable,
	getmetatable = getmetatable,
	rawget = rawget,
	rawset = rawset,
	rawequal = rawequal,
	rawlen = rawlen,
	string = string,
	table = table,
	math = math,
	os = os,
	coroutine = coroutine,
	bit32 = bit32,
	utf8 = utf8,
	buffer = buffer,
	tick = os.clock,
	game = class,
}

local g = {}
local by___path = {}

local class2

local function makeNode(path, name, parent) -- 6 equivalent calls inferred from this helper
	return setmetatable({
		__path = path,
		__name = name,
		__parent = parent,
	}, class2)
end

class2 = {
	__index = function(self, key)
		if type(key) == "string" and key:sub(1, 2) == "__" then
			return rawget(self, key)
		end
		if key == "Parent" then
			return self.__parent
		end
		if key == "Name" then
			return self.__name
		end
		if key == "FindFirstAncestor" then
			return function(_, name)
				local __parent = self.__parent
				while __parent ~= nil do
					if __parent.__name == name then
						return __parent
					end
					__parent = __parent.__parent
				end
				return nil
			end
		end

		local __override = self.__overrides and self.__overrides[key]
		if __override ~= nil then
			return __override
		end

		return makeNode(self.__path .. "/" .. key, key, self) -- inferred equivalent call
	end,
}

local function Require(Script)
	assert(type(Script) == "table" and Script.__path, "custom require expects a module node")

	if Script.__value ~= nil then
		return Script.__value
	end

	local __path = Script.__path
	if isModuleDir(__path) then -- inferred equivalent call
		__path ..= "/init"
	end

	if by___path[__path] ~= nil then
		return by___path[__path]
	end

	local text = __path .. ".lua"
	if not fs.exists(text) then
		text = __path .. ".luau"
	end

	local fileToString = fs.readFileToString(text)
	local compile = luau.compile(fileToString)

	local object = setmetatable({
		script = Script,
		require = Require,
		_G = g,
	}, { __index = v })

	local loaded = luau.load(compile, text, object)
	local result = loaded()
	by___path[__path] = result
	return result
end

local node = makeNode(path, "Packages") -- inferred equivalent call
local node2 = makeNode(match, "ErrorReporters", node) -- inferred equivalent call
local node3 = makeNode(text2, "SentrySdk", node) -- inferred equivalent call
node.__overrides = {
	ErrorReporters = node2,
	SentrySdk = node3,
	Cryo = makeNode(path .. "/Cryo", "Cryo", node), -- inferred equivalent call
	t = makeNode(path .. "/t", "t", node), -- inferred equivalent call
}
node.__overrides.Cryo.__value = value
node.__overrides.t.__value = object

local SentryReporter = Require(node2.Sentry.SentryReporter)
local ErrorReport = Require(node2.Sentry.ErrorReport)

local match2 = SENTRY_DSN:match("@([^/]+)") or "?"

local errorReport

local function summarizeBreadcrumbs(): string
	local texts = {}
	for k, breadcrumb in errorReport.breadcrumbs do
		table.insert(
			texts,
			string.format(
				"      #%d [%s/%s] %s",
				k,
				tostring(breadcrumb.type),
				tostring(breadcrumb.category),
				tostring(breadcrumb.message)
			)
		)
	end

	return table.concat(texts, "\n")
end

local sentryReporter = SentryReporter.new({
	httpService = httpService,
	dsn = SENTRY_DSN,
	environment = "development",
	release = "error-reporter-test",
	sentryClientSuccessCallback = function()
		print("---- Sentry report accepted ----")
		print("  environment:", "development")
		print("  release:", "error-reporter-test")
		print("  dsn host:", match2)
		print("  level:", tostring(errorReport.level))
		print("  message:", tostring(errorReport.message))
		print("  attributes:", httpService:JSONEncode(errorReport.attributes))
		print("  customMetadata:", httpService:JSONEncode(errorReport.customMetadata))
		print("  breadcrumbs:", #errorReport.breadcrumbs)
		if #errorReport.breadcrumbs > 0 then
			print(summarizeBreadcrumbs())
		end
		print("--------------------------------")
	end,
	sentryClientFailureCallback = function(p)
		print("[callback] sentryClientFailureCallback fired:", tostring(p))
	end,
})

errorReport = ErrorReport.fromMessageAndStack(
	"Testing TestErrorReporter",
	"Script 'CartService', Line 142 - submitOrder\nScript 'PurchaseFlow', Line 88 - startCheckout",
	"error"
)

errorReport:addAttributes({
	appVersion = "1.2.3",
	baseOs = "iOS",
	systemVersion = "17.5",
	deviceName = "iPhone 15",
	networkType = "wifi",
})

errorReport:addCustomMetadata({
	checkout = {
		cart_id = "cart_abc123",
		item_count = 3,
	},
})

errorReport:addBreadcrumb({
	type = "navigation",
	category = "navigation",
	message = "Opened Avatar editor",
	data = { from = "/home", to = "/avatar" },
	timestamp = os.time() - 10,
})
errorReport:addBreadcrumb({
	type = "ui",
	category = "ui.click",
	message = "Tapped Buy",
	level = "info",
})

print("Report breadcrumbs:", #errorReport.breadcrumbs)
print("Sending error report to Sentry (context + threads + breadcrumbs)...")

sentryReporter:sendErrorReport(errorReport)

sentryReporter:stop()
print("Done. Check the Sentry issue for the breadcrumb trail.")