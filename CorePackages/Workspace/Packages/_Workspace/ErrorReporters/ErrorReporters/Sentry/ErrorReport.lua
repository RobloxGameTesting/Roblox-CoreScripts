local parent = script:FindFirstAncestor("ErrorReporters").Parent
local Cryo = require(parent.Cryo)
local t = require(parent.t)
local SentrySdk = require(parent.SentrySdk)
local ProcessErrorStack = require(script.Parent.Parent.ProcessErrorStack)
local Constants = require(script.Parent.Constants)

local optional = t.optional(t.map(t.string, t.some(t.string, t.number, t.boolean)))

local function fn(items)
	local function checkTypeRecursive(items)
		if type(items) == "table" then
			for k, item in pairs(items) do
				local success, result = checkTypeRecursive(item)
				if not success then
					return false, string.format("error when checking key: %s - %s", k, result or "unknown error")
				end
			end
			return true, nil
		end
		local some = t.some(t.string, t.number, t.boolean)
		return some(items), nil
	end

	local v, v2 = checkTypeRecursive(items)
	return v, v2
end

local optional2 = t.optional(t.map(t.string, fn))

local mapped = t.map(t.string, t.some(t.string, t.number, t.boolean))
local optional3 = t.optional(t.map(t.string, mapped))

local interface = t.interface({
	type = t.optional(t.string),
	category = t.optional(t.string),
	message = t.optional(t.string),
	data = t.optional(t.table),
	level = t.optional(t.string),
	timestamp = t.optional(t.number),
	origin = t.optional(t.string),
})
local optional4 = t.optional(t.array(interface))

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

local intersection = t.intersection(t.strictInterface({
	threads = t.map(t.string, strictInterface2),

	message = t.optional(t.string),
	level = t.optional(t.string),

	attributes = optional,
	annotations = optional2,
	tags = t.optional(t.map(t.string, t.string)),

	customMetadata = optional3,
	breadcrumbs = optional4,
	timestamp = t.optional(t.number),
}))

local ErrorReport = {
	IAttributes = optional,
	IAnnotations = optional2,
	ICustomMetadata = optional3,
	IBreadcrumbs = optional4,
}
ErrorReport.__index = ErrorReport

function ErrorReport.validate(value)
	return intersection(value)
end

function ErrorReport.new()
	local self = {
		threads = {},
		attributes = {},
		annotations = {},
		customMetadata = {},
		breadcrumbs = {},
	}

	setmetatable(self, ErrorReport)

	return self
end

function ErrorReport:addAttributes(p)
	if type(p) ~= "table" then
		warn("Cannot add attributes of type: ", type(p))
		return
	end

	local attributes = self.attributes

	attributes = Cryo.Dictionary.join(attributes, p)

	self.attributes = attributes
end

function ErrorReport:addAnnotations(annotations)
	if type(annotations) ~= "table" then
		warn("Cannot add annotations of type: ", type(annotations))
		return
	end

	local annotations2 = self.annotations

	annotations2 = Cryo.Dictionary.join(annotations2, annotations)

	self.annotations = annotations2
end

local function sanitizeCustomMetadataGroup(items)
	if type(items) ~= "table" then
		return nil
	end

	local result = {}

	for k, item in pairs(items) do
		local typeName = type(item)
		if typeName == "string" or typeName == "number" or typeName == "boolean" then
			result[k] = item
		end
	end

	if next(result) == nil then
		return nil
	end

	return result
end

function ErrorReport:addCustomMetadata(items)
	if type(items) ~= "table" then
		warn("Cannot add custom metadata of type: ", type(items))
		return
	end

	local customMetadata = self.customMetadata

	for k, item in pairs(items) do
		local result = sanitizeCustomMetadataGroup(item)
		if result ~= nil then
			local entry = customMetadata[k]
			if entry ~= nil then
				customMetadata[k] = Cryo.Dictionary.join(entry, result)
			else
				customMetadata[k] = result
			end
		end
	end

	self.customMetadata = customMetadata
end

function ErrorReport:addBreadcrumb(object)
	if type(object) ~= "table" then
		warn("Cannot add breadcrumb of type: ", type(object))
		return
	end

	local breadcrumb = {
		type = object.type or "default",
		category = object.category,
		message = object.message,
		data = object.data,
		level = object.level or "info",
		origin = object.origin,
		timestamp = object.timestamp or os.time(),
	}

	table.insert(self.breadcrumbs, breadcrumb)
end

function ErrorReport:addBreadcrumbs(list)
	if type(list) ~= "table" then
		warn("Cannot add breadcrumbs of type: ", type(list))
		return
	end

	for _, item in ipairs(list) do
		self:addBreadcrumb(item)
	end
end

function ErrorReport.fromMessageAndStack(message: string, stack: string, level)
	local errorReport = ErrorReport.new()

	errorReport.message = message
	errorReport.level = level or Constants.DEFAULT_ERROR_LEVEL

	local stack2, v = ProcessErrorStack(stack)

	for _, v2 in stack2 do
		if v2.sourceCode and v[v2.sourceCode] then
			v2.sourceCode = v[v2.sourceCode].path
		end
	end

	errorReport.threads = {
		main = {
			name = "main",
			stack = stack2,
		},
	}

	return errorReport
end

function ErrorReport:fromDetails()
	local errorReport

	if self.stack then
		errorReport = ErrorReport.fromMessageAndStack(self.message, self.stack, self.level)
	else
		errorReport = ErrorReport.new()
		errorReport.message = self.message
		errorReport.level = self.level or Constants.DEFAULT_ERROR_LEVEL
	end

	if self.annotations then
		errorReport:addAnnotations(self.annotations)
	end

	return errorReport
end

return ErrorReport