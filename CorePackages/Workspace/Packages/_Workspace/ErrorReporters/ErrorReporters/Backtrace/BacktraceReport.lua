local parent = script:FindFirstAncestor("ErrorReporters").Parent
local HttpService = game:GetService("HttpService")

local Cryo = require(parent.Cryo)
local t = require(parent.t)

local ProcessErrorStack = require(script.Parent.Parent.ProcessErrorStack)

local strictInterface = t.strictInterface({
	guessed_frame = t.optional(t.boolean),
	funcName = t.optional(t.string),
	address = t.optional(t.string),
	line = t.optional(t.string),
	column = t.optional(t.string),
	sourceCode = t.optional(t.string),
	library = t.optional(t.string),
	debug_identifier = t.optional(t.string),
	faulted = t.optional(t.boolean),
	registers = t.optional(t.map(t.string, t.some(t.string, t.number))),
})

local strictInterface2 = t.strictInterface({
	name = t.optional(t.string),
	fault = t.optional(t.boolean),
	stack = t.optional(t.array(strictInterface)),
})

local strictInterface3 = t.strictInterface({
	name = t.string,
	registers = t.map(t.string, t.string),
})

local strictInterface4 = t.strictInterface({
	text = t.optional(t.string),
	startLine = t.optional(t.number),
	startColumn = t.optional(t.number),
	startPos = t.optional(t.number),
	path = t.optional(t.string),
	tabWidth = t.optional(t.number),
})

local strictInterface5 = t.strictInterface({
	read = t.boolean,
	write = t.boolean,
	exec = t.boolean,
})

local strictInterface6 = t.strictInterface({
	start = t.string,
	size = t.optional(t.number),
	data = t.optional(t.string),
	perms = t.optional(strictInterface5),
})

local strictInterface7 = t.strictInterface({
	start = t.string,
	size = t.number,
	code_file = t.optional(t.string),
	version = t.optional(t.string),
	debug_file = t.optional(t.string),
	debug_identifier = t.optional(t.string),
	debug_file_exists = t.optional(t.boolean),
})

local optional = t.optional(t.map(t.string, t.some(t.string, t.number, t.boolean)))

local function fn(items)
	local function checkTypeRecursive(items)
		if type(items) == "table" then
			for k, item in pairs(items) do
				local success, result = checkTypeRecursive(item)
				if not success then
					return false, string.format("error when checking key: %s - %s", k, result)
				end
			end
			return true
		end
		local some = t.some(t.string, t.number, t.boolean)
		return some(items)
	end

	return checkTypeRecursive(items)
end

local optional2 = t.optional(t.map(t.string, fn))

local intersection = t.intersection(
	t.strictInterface({
		uuid = t.string,
		timestamp = t.number,
		lang = t.string,
		langVersion = t.string,
		agent = t.string,
		agentVersion = t.string,
		threads = t.map(t.string, strictInterface2),
		mainThread = t.string,

		attributes = optional,
		annotations = optional2,
		symbolication = t.optional(t.literal("minidump")),
		entryThread = t.optional(t.string),
		arch = t.optional(strictInterface3),
		fingerprint = t.optional(t.string),
		classifiers = t.optional(t.array(t.string)),
		sourceCode = t.optional(t.map(t.string, strictInterface4)),
		memory = t.optional(t.array(strictInterface6)),
		modules = t.optional(t.array(strictInterface7)),
	}),
	function(p)
		local found = false

		local threads = p.threads
		for _, thread in pairs(threads) do
			local stack = thread.stack
			if stack ~= nil then
				for _, v in ipairs(stack) do
					if v.registers ~= nil then
						found = true
						break
					end
				end
			end
			if found then
				break
			end
		end

		if found and p.arch == nil then
			return false, "arch must exist if you want to have registers in the stack"
		end
		return true
	end
)

local BacktraceReport = {
	IAttributes = optional,
	IAnnotations = optional2,
}
BacktraceReport.__index = BacktraceReport

local function fn2(sourceCode) -- 2 equivalent calls inferred from this helper
	if sourceCode and type(sourceCode) == "table" then
		local keys = Cryo.Dictionary.keys(sourceCode)
		if #keys > 0 then
			local entry = sourceCode[keys[1]]
			if entry and entry.path ~= nil then
				return entry.path
			end
		end
	end
	return ""
end

function BacktraceReport.validate(value)
	return intersection(value)
end

function BacktraceReport.new()
	local self = {
		uuid = HttpService:GenerateGUID(false):lower(),
		timestamp = os.time(),
		lang = "lua",
		langVersion = "Roblox",
		agent = "backtrace-Lua",
		agentVersion = "0.1.0",
		threads = {},
		mainThread = "default",
	}

	setmetatable(self, BacktraceReport)

	return self
end

function BacktraceReport:addAttributes(p)
	if type(p) ~= "table" then
		warn("Cannot add attributes of type: ", type(p))
		return
	end

	local attributes = self.attributes or {}

	local joined = Cryo.Dictionary.join(attributes, p)

	self.attributes = joined
end

function BacktraceReport:addAnnotations(annotations)
	if type(annotations) ~= "table" then
		warn("Cannot add annotations of type: ", type(annotations))
		return
	end

	local annotations2 = self.annotations or {}

	local joined = Cryo.Dictionary.join(annotations2, annotations)

	self.annotations = joined
end

function BacktraceReport:addStackToThread(stack, name)
	local threads = self.threads

	threads = Cryo.Dictionary.join(threads, {
		[name] = {
			name = name,
			stack = stack,
		},
	})

	self.threads = threads
end

function BacktraceReport:addStackToMainThread(stack)
	self:addStackToThread(stack, self.mainThread)
end

function BacktraceReport.fromMessageAndStack(errormessage, p)
	local backtraceReport = BacktraceReport.new()

	backtraceReport:addAttributes({ ["error.message"] = errormessage })

	local v, sourceCode = ProcessErrorStack(p)
	backtraceReport:addStackToMainThread(v)
	backtraceReport.sourceCode = sourceCode

	backtraceReport:addAttributes({
		MainSourcePath = fn2(backtraceReport.sourceCode), -- inferred equivalent call
	})

	return backtraceReport
end

function BacktraceReport:fromDetails()
	local backtraceReport = BacktraceReport.new()

	backtraceReport:addAttributes({ ["error.message"] = self.message })

	backtraceReport.sourceCode = {}

	local v = 0
	for i, stack in ipairs(self.stacks) do
		local v2, v3, v4 = ProcessErrorStack(stack, v)
		if i == 1 then
			backtraceReport:addStackToMainThread(v2)
		else
			backtraceReport:addStackToThread(v2, "stack" .. i)
		end
		backtraceReport.sourceCode = Cryo.Dictionary.join(backtraceReport.sourceCode, v3)
		v = v4
	end

	backtraceReport:addAnnotations(self.annotations)

	backtraceReport:addAttributes({
		MainSourcePath = fn2(backtraceReport.sourceCode), -- inferred equivalent call
	})

	return backtraceReport
end

return BacktraceReport