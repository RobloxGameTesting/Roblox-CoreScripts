-- 6 of 6 functions are the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and take their names from there

local srcWorkspace = script.Parent.Parent
local languageWorkspace = srcWorkspace.language
local Packages = srcWorkspace.Parent

local LuauPolyfill = require(Packages.LuauPolyfill)
local Array = LuauPolyfill.Array
local Error = LuauPolyfill.Error
local Object = LuauPolyfill.Object

local HttpService = game:GetService("HttpService")

local isObjectLike = require(srcWorkspace.jsutils.isObjectLike).isObjectLike

local ast = require(languageWorkspace.ast)

local source2 = require(languageWorkspace.source)

local locationModule = require(languageWorkspace.location)

local getLocation = locationModule.getLocation
local printLocationModule = require(languageWorkspace.printLocation)
local printLocation = printLocationModule.printLocation
local printSourceLocation = printLocationModule.printSourceLocation

local printError
local undefinedIfEmpty

local GraphQLError = (setmetatable({}, { __index = Error }))
GraphQLError.__index = GraphQLError
function GraphQLError:__tostring()
	return printError(self)
end

function GraphQLError.new(message: string, nodes, source, positions, path, originalError, extensions)
	local self = Error.new(message)

	self.name = "GraphQLError"
	self.originalError = originalError

	self.nodes = undefinedIfEmpty(
		if Array.isArray(nodes) then nodes elseif nodes then { nodes } else nil
	)

	local nodeLocations = {}

	if self.nodes then
		for _, node in ipairs(self.nodes) do
			local loc = node.loc
			if loc ~= nil then
				table.insert(nodeLocations, loc)
			end
		end
	end
	nodeLocations = undefinedIfEmpty(nodeLocations)

	self.source = if source then source elseif nodeLocations == nil then nil else nodeLocations[1].source

	if positions then
		self.positions = positions
	elseif not nodeLocations then
		self.positions = nil
	else
		self.positions = Array.map(nodeLocations, function(nodeLocation)
			return nodeLocation.start
		end)
	end

	if positions and source then
		self.locations = Array.map(positions, function(position)
			return getLocation(source, position)
		end)
	elseif nodeLocations then
		self.locations = Array.map(nodeLocations, function(nodeLocation)
			return getLocation(nodeLocation.source, nodeLocation.start)
		end)
	else
		self.locations = nil
	end

	self.path = path or nil

	local originalExtensions = if originalError then originalError.extensions else nil

	if extensions == nil and isObjectLike(originalExtensions) then
		self.extensions = Object.assign({}, originalExtensions)
	else
		self.extensions = extensions or nil
	end

	if originalError and originalError.stack then
		self.stack = originalError.stack
	end

	return setmetatable(self, GraphQLError)
end

function GraphQLError.toString(error_)
	return printError(error_)
end

function GraphQLError:toJSON()
	local enumerableProps = { "message" }
	if self.locations ~= nil then
		table.insert(enumerableProps, "locations")
	end
	if self.path ~= nil then
		table.insert(enumerableProps, "path")
	end
	if self.extensions ~= nil then
		table.insert(enumerableProps, "extensions")
	end

	return "{" .. Array.join(
		Array.map(enumerableProps, function(key)
			return HttpService:JSONEncode(key) .. ":" .. HttpService:JSONEncode(self[key])
		end),
		","
	) .. "}"
end

function undefinedIfEmpty(array)
	return if array == nil or #array == 0 then nil else array
end

function printError(error_)
	local output = error_.message

	if error_.nodes ~= nil then
		for i = 1, #error_.nodes do
			local node = error_.nodes[i]
			if node.loc ~= nil then
				output ..= "\n\n" .. printLocation(node.loc)
			end
		end
	elseif error_.source ~= nil and error_.locations ~= nil then
		for i = 1, #error_.locations do
			local location = error_.locations[i]
			output ..= "\n\n" .. printSourceLocation(error_.source, location)
		end
	end

	return output
end

return {
	printError = printError,
	GraphQLError = GraphQLError,
}