-- 6 of 6 functions are the same as in LuauPolyfill 1.2.3 (Roblox/luau-polyfill, MIT) and take their names from there

local LuauPolyfill = script.Parent.Parent
local Packages = LuauPolyfill.Parent

local Collections = require(Packages.Collections)
local Array = Collections.Array
local Object = Collections.Object
local Boolean = require(Packages.Boolean)
local String = require(Packages.String)
local types = require(Packages.ES7Types)
local inspect = Collections.inspect

local Error = require(LuauPolyfill.Error)
local instanceof = require(Packages.InstanceOf)

local process = {
	stderr = {
		isTTY = false,
		columns = 0,
		hasColors = function(...): boolean
			return true
		end,
	},
}

function ErrorCaptureStackTrace(p, ...)
	Error.captureStackTrace(p, ...)
end

local function removeColors(p)
	return p
end

local blue = ""
local green = ""
local red = ""
local white = ""
local kReadableOperator = {
	deepStrictEqual = "Expected values to be strictly deep-equal:",
	strictEqual = "Expected values to be strictly equal:",
	strictEqualObject = 'Expected "actual" to be reference-equal to "expected":',
	deepEqual = "Expected values to be loosely deep-equal:",
	notDeepStrictEqual = 'Expected "actual" not to be strictly deep-equal to:',
	notStrictEqual = 'Expected "actual" to be strictly unequal to:',
	notStrictEqualObject = 'Expected "actual" not to be reference-equal to "expected":',
	notDeepEqual = 'Expected "actual" not to be loosely deep-equal to:',
	notIdentical = "Values have same structure but are not reference-equal:",
	notDeepEqualUnequal = "Expected values not to be loosely deep-equal:",
}

local function copyError(source) -- 2 equivalent calls inferred from this helper
	local keys = Object.keys(source)

	local target = {}
	for _, key in keys do
		target[key] = source[key]
	end
	target.message = source.message
	return target
end

local function inspectValue(val) -- 5 equivalent calls inferred from this helper
	return inspect(val, {
		compact = false,
		customInspect = false,
		depth = 1000,
		maxArrayLength = math.huge,
		showHidden = false,
		showProxy = false,
		sorted = true,
		getters = true,
	})
end

local function createErrDiff(actual, expected, operator): string
	local other = ""
	local res = ""
	local end_ = ""
	local skipped = false
	local actualInspected = inspectValue(actual) -- inferred equivalent call
	local actualLines = String.split(actualInspected, "\n")
	local expectedLines = String.split(inspectValue(expected), "\n") -- inferred equivalent call

	local count = 0
	local indicator = ""

	if
		operator == "strictEqual"
		and (
			typeof(actual) == "table" and actual ~= nil and typeof(expected) == "table" and expected ~= nil
			or typeof(actual) == "function" and typeof(expected) == "function"
		)
	then
		operator = "strictEqualObject"
	end

	if #actualLines == 1 and #expectedLines == 1 and actualLines[1] ~= expectedLines[1] then
		local actualRaw = actualLines[1]
		local expectedLine = if Boolean.toJSBoolean(false) then expectedLines[1] else expectedLines[1]
		local inputLength = string.len(actualRaw) + string.len(expectedLine)

		if inputLength <= 12 then
			if
				(typeof(actual) ~= "table" or actual == nil)
				and (typeof(expected) ~= "table" or expected == nil)
				and (actual ~= 0 or expected ~= 0)
			then
				return ("%s\n\n"):format(kReadableOperator[operator])
					.. ("%s !== %s\n"):format(actualLines[1], expectedLines[1])
			end
		elseif
			operator ~= "strictEqualObject"
			and inputLength < (if process.stderr.isTTY then process.stderr.columns else 80)
		then
			while string.sub(actualRaw, count + 1, count + 1) == string.sub(expectedLine, count + 1, count + 1) do
				count += 1
			end

			if count > 2 then
				indicator = ("\n  %s^"):format(string.rep(" ", count))
				count = 0
			end
		end
	end

	local actualLine2 = actualLines[#actualLines]
	local expectedLine2 = expectedLines[#expectedLines]
	while actualLine2 == expectedLine2 do
		local i_ = count
		count += 1
		if i_ < 3 then
			end_ = ("\n  %s%s"):format(actualLine2, end_)
		else
			other = actualLine2
		end
		table.remove(actualLines)
		table.remove(expectedLines)
		if #actualLines == 0 or #expectedLines == 0 then
			break
		end
		actualLine2 = actualLines[#actualLines]
		expectedLine2 = expectedLines[#expectedLines]
	end

	local maxLines = math.max(#actualLines, #expectedLines)

	if maxLines == 0 then
		local actualLines_ = String.split(actualInspected, "\n")

		if #actualLines_ > 50 then
			actualLines_[47] = ("%s...%s"):format(blue, white)
			while #actualLines_ > 47 do
				table.remove(actualLines_)
			end
		end

		return ("%s\n\n"):format("Values have same structure but are not reference-equal:")
			.. ("%s\n"):format(Array.join(actualLines_, "\n"))
	end

	if count >= 5 then
		end_ = ("\n%s...%s%s"):format(blue, white, end_)
		skipped = true
	end
	if other ~= "" then
		end_ = ("\n  %s%s"):format(other, end_)
		other = ""
	end

	local printedLines = 0
	local identical = 0
	local msg = kReadableOperator[operator] .. ("\n%s+ actual%s %s- expected%s"):format(green, white, red, white)
	local skippedMsg = (" %s...%s Lines skipped"):format(blue, white)

	local lines = actualLines
	local plusMinus = ("%s+%s"):format(green, white)
	local maxLength = #expectedLines
	if maxLines > #actualLines then
		lines = expectedLines
		plusMinus = ("%s-%s"):format(red, white)
		maxLength = #actualLines
	end

	for ii = 1, maxLines do
		if ii > maxLength then
			if identical > 2 then
				if identical > 3 then
					if identical > 4 then
						if identical == 5 then
							res ..= ("\n  %s"):format(lines[ii - 3])
							printedLines += 1
						else
							res ..= ("\n%s...%s"):format(blue, white)
							skipped = true
						end
					end
					res ..= ("\n  %s"):format(lines[ii - 2])
					printedLines += 1
				end
				res ..= ("\n  %s"):format(lines[ii - 1])
				printedLines += 1
			end

			identical = 0

			if lines == actualLines then
				res ..= ("\n%s %s"):format(plusMinus, lines[ii])
			else
				other ..= ("\n%s %s"):format(plusMinus, lines[ii])
			end
			printedLines += 1
		else
			local expectedLine = expectedLines[ii]
			local actualLine = actualLines[ii]

			local divergingLines = actualLine ~= expectedLine
				and (
					not Boolean.toJSBoolean(String.endsWith(actualLine, ","))
					or String.slice(actualLine, 0, -1) ~= expectedLine
				)

			if
				divergingLines
				and String.endsWith(expectedLine, ",")
				and String.slice(expectedLine, 0, -1) == actualLine
			then
				divergingLines = false
				actualLine ..= ","
			end
			if divergingLines then
				if identical > 2 then
					if identical > 3 then
						if identical > 4 then
							if identical == 5 then
								res ..= ("\n  %s"):format(actualLines[ii - 3])
								printedLines += 1
							else
								res ..= ("\n%s...%s"):format(blue, white)
								skipped = true
							end
						end
						res ..= ("\n  %s"):format(actualLines[ii - 2])
						printedLines += 1
					end
					res ..= ("\n  %s"):format(actualLines[ii - 1])
					printedLines += 1
				end

				identical = 0

				res ..= ("\n%s+%s %s"):format(green, white, actualLine)
				other ..= ("\n%s-%s %s"):format(red, white, expectedLine)
				printedLines += 2
			else
				res ..= other
				other = ""
				identical += 1

				if identical <= 2 then
					res ..= ("\n  %s"):format(actualLine)
					printedLines += 1
				end
			end
		end

		if printedLines > 50 and ii < maxLines - 2 then
			return ("%s%s\n%s\n%s...%s%s\n"):format(msg, skippedMsg, res, blue, white, other)
				.. ("%s...%s"):format(blue, white)
		end
	end

	return ("%s%s\n%s%s%s%s"):format(msg, if skipped then skippedMsg else "", res, other, end_, indicator)
end

local AssertionError = (setmetatable({}, { __index = Error }))

AssertionError.__index = AssertionError
function AssertionError:__tostring()
	return self:toString()
end

function AssertionError.new(options)
	local self
	local message = options.message
	local operator = options.operator
	local stackStartFn = options.stackStartFn
	local actual, expected = options.actual, options.expected

	if message ~= nil then
		self = setmetatable(Error.new(tostring(message)), AssertionError)
	else
		if process.stderr.isTTY then
			if process.stderr:hasColors() then
				blue = "\27[34m"
				green = "\27[32m"
				white = "\27[39m"
				red = "\27[31m"
			else
				blue = ""
				green = ""
				white = ""
				red = ""
			end
		end

		if
			typeof(actual) == "table"
			and actual ~= nil
			and typeof(expected) == "table"
			and expected ~= nil
			and Array.indexOf(Object.keys(actual), "stack") ~= -1
			and instanceof(actual, Error)
			and Array.indexOf(Object.keys(expected), "stack") ~= -1
			and instanceof(expected, Error)
		then
			actual = copyError(actual) -- inferred equivalent call
			expected = copyError(expected) -- inferred equivalent call
		end
		if operator == "deepStrictEqual" or operator == "strictEqual" then
			self = setmetatable(Error.new(createErrDiff(actual, expected, operator)), AssertionError)
		elseif operator == "notDeepStrictEqual" or operator == "notStrictEqual" then
			local base = kReadableOperator[operator]
			local res = String.split(inspectValue(actual), "\n") -- inferred equivalent call

			if
				operator == "notStrictEqual"
				and (typeof(actual) == "table" and actual ~= nil or typeof(actual) == "function")
			then
				base = 'Expected "actual" not to be reference-equal to "expected":'
			end

			if #res > 50 then
				res[47] = ("%s...%s"):format(blue, white)
				while #res > 47 do
					table.remove(res)
				end
			end

			if #res == 1 then
				self = setmetatable(
					Error.new(("%s%s%s"):format(base, string.len(res[1]) > 5 and "\n\n" or " ", res[1])),
					AssertionError
				)
			else
				self = setmetatable(Error.new(("%s\n\n%s\n"):format(base, Array.join(res, "\n"))), AssertionError)
			end
		else
			local res = inspectValue(actual) -- inferred equivalent call
			local other = inspectValue(expected) -- inferred equivalent call
			local knownOperator = kReadableOperator[tostring(operator)]
			if operator == "notDeepEqual" and res == other then
				res = ("%s\n\n%s"):format(knownOperator, res)
				if string.len(res) > 1024 then
					res = ("%s..."):format(String.slice(res, 0, 1021))
				end
				self = setmetatable(Error.new(res), AssertionError)
			else
				if string.len(res) > 512 then
					res = ("%s..."):format(String.slice(res, 0, 509))
				end
				if string.len(other) > 512 then
					other = ("%s..."):format(String.slice(other, 0, 509))
				end
				if operator == "deepEqual" then
					res = ("%s\n\n%s\n\nshould loosely deep-equal\n\n"):format(knownOperator, res)
				else
					local newOp = kReadableOperator[("%sUnequal"):format(tostring(operator))]
					if Boolean.toJSBoolean(newOp) then
						res = ("%s\n\n%s\n\nshould not loosely deep-equal\n\n"):format(newOp, res)
					else
						other = (" %s %s"):format(tostring(operator), other)
					end
				end
				self = setmetatable(Error.new(("%s%s"):format(res, other)), AssertionError)
			end
		end
	end

	self.generatedMessage = not Boolean.toJSBoolean(message)

	self.name = "AssertionError [ERR_ASSERTION]"
	self.code = "ERR_ASSERTION"

	self.actual = actual
	self.expected = expected
	self.operator = operator

	ErrorCaptureStackTrace(self, stackStartFn or AssertionError.new)

	self.name = "AssertionError"
	return self
end

function AssertionError:toString(): string
	return ("%s [%s]: %s"):format(self.name, self.code, self.message)
end

AssertionError.name = "AssertionError"

return { AssertionError = AssertionError }