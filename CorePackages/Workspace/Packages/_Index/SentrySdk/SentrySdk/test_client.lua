local luau = require("@std/luau")
local fs = require("@std/fs")
local json = require("@std/json")
local net = require("@std/net")
local process = require("@std/process")

local arg = process.args[1]
local dir = arg:match("^(.*)/[^/]+$") or "."

local SENTRY_DSN = process.args[2] or process.env.SENTRY_DSN
if not SENTRY_DSN or SENTRY_DSN == "" then
	print("ERROR: no DSN provided.")
	print('  lute test_client.lua "<your-sentry-dsn>"')
	print("  or set SENTRY_DSN in the environment")
	process.exit(1)
end

if not fs.exists(dir .. "/Client.lua") then
	print(`ERROR: cannot find {dir}/Client.lua`)
	process.exit(1)
end

local HttpService = {}
function HttpService:JSONEncode(p)
	return json.serialize(p)
end
function HttpService:JSONDecode(p)
	return json.deserialize(p)
end
function HttpService:RequestInternal(data)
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

local dict = {
	HttpService = HttpService,
	RunService = {
		IsStudio = function(_): boolean
			return false
		end,
		GetRobloxVersion = function(_): string
			return "version-9.999.0.9999999"
		end,
	},
}
local class = setmetatable({ PlaceId = 0, JobId = "lute-test-job" }, {})
function class:GetService(key)
	return dict[key]
end
function class:DefineFastFlag(): boolean
	return false
end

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
	game = class,
}

local g = {}
local by___base = {}

local class2, class3

local function parentDir(__dir) -- 1 equivalent call inferred from this helper
	return __dir:match("^(.*)/[^/]+$") or "."
end

local function folderNode(dir) -- 2 equivalent calls inferred from this helper
	return setmetatable({ __dir = dir, __isFolder = true }, class3)
end

local function fileNode(base, parent) -- 2 equivalent calls inferred from this helper
	return setmetatable({ __base = base, __parent = parent, __isFile = true }, class2)
end

class3 = {
	__index = function(self, key)
		if key == "Parent" then
			return folderNode(parentDir(self.__dir)) -- inferred equivalent call
		end
		return fileNode(self.__dir .. "/" .. key, self) -- inferred equivalent call
	end,
}

class2 = {
	__index = function(self, key)
		if key == "Parent" then
			return self.__parent
		end
		error(`unsupported instance access: .{tostring(key)} on module file`)
	end,
}

local function Require(Script)
	assert(type(Script) == "table" and Script.__isFile, "custom require expects a module node")
	local __base = Script.__base
	if by___base[__base] ~= nil then
		return by___base[__base]
	end

	local text = __base .. ".lua"
	if not fs.exists(text) then
		text = __base .. ".luau"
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
	by___base[__base] = result
	return result
end
local parent = folderNode(dir) -- inferred equivalent call
local Script = fileNode(dir .. "/Client", parent) -- inferred equivalent call
local result = Require(Script)

local result2 = result:new({
	dsn = SENTRY_DSN,
	environment = "sentry-sdk-test",
	release = "sentry-sdk-test",
}, HttpService)

result2:set_tag("test_run", "breadcrumb-lute")
result2:add_breadcrumb({ type = "ui", category = "ui.click", message = "client-level crumb" })

local stacktrace = {
	frames = {
		{
			filename = "CartService.lua",
			abs_path = "CartService.lua",
			["function"] = "submitOrder",
			lineno = 142,
			colno = 9,
			in_app = true,
		},
		{
			filename = "PurchaseFlow.lua",
			abs_path = "PurchaseFlow.lua",
			["function"] = "startCheckout",
			lineno = 88,
			in_app = true,
		},
	},
}

local options = {
	app = {
		app_version = "1.2.3",
		app_build = "4567",
	},
	device = {
		name = "iPhone 15",
		model = "iPhone16,1",
		manufacturer = "Apple",
		memory_size = 8_000_000_000,
	},
	checkout = {
		cart_id = "cart_abc123",
		item_count = 3,
	},
}

local v2 = {
	values = {
		{
			id = 1,
			name = "main",
			main = true,
			crashed = true,
			stacktrace = stacktrace,
		},
		{
			id = 2,
			name = "PrefetchWorker",
			main = false,
			crashed = false,
			stacktrace = {
				frames = {
					{ filename = "PrefetchWorker.lua", ["function"] = "run", lineno = 27, in_app = true },
				},
			},
		},
	},
}

print("Sending exception to Sentry with context, threads, stacktrace, and breadcrumbs...")

result2:capture_exception(
	{ type = "LuaError", message = "Breadcrumb test from lute", stacktrace = stacktrace },
	"error",
	options,
	v2,
	function(p, p2, p3)
		print("---- Sentry response ----")
		print("callback success:", p)
		print("eventId:", tostring(p3))
		if type(p2) == "table" and type(p2.body) == "table" then
			print("HTTP status:", tostring(p2.body.StatusCode))
			print("HTTP body:", tostring(p2.body.Body))
		elseif type(p2) == "table" then
			print("error:", tostring(p2.error))
		end
		print("-------------------------")
	end,
	{
		{
			type = "navigation",
			category = "navigation",
			message = "Opened Avatar editor",
			timestamp = os.time() - 10,
			data = { from = "/home", to = "/avatar" },
		},
		{
			type = "ui",
			category = "ui.click",
			message = "Tapped Buy",
			level = "info",
			timestamp = os.time(),
		},
	}
)