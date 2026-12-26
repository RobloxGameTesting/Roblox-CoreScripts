local Package = script.Parent.Parent
local LuauPolyfill = require(Package.LuauPolyfill)

local Stub = {}
local GraphQL = require(Package.GraphQL)
local GraphQLObjectType = GraphQL.GraphQLObjectType

local GraphQLInterfaceType = GraphQL.GraphQLInterfaceType

local GraphQLInputObjectType = GraphQL.GraphQLInputObjectType

local GraphQLString = GraphQL.GraphQLString

local GraphQLInt = GraphQL.GraphQLInt
local GraphQLFloat = GraphQL.GraphQLFloat
local GraphQLBoolean = GraphQL.GraphQLBoolean
local GraphQLID = GraphQL.GraphQLID

local Kind = GraphQL.Kind

local GraphQLList = GraphQL.GraphQLList
local GraphQLNonNull = GraphQL.GraphQLNonNull

local function createNamedStub(name: string, kind)
	local kind2
	if kind == "object" then
		kind2 = GraphQLObjectType
	elseif kind == "interface" then
		kind2 = GraphQLInterfaceType
	else
		kind2 = GraphQLInputObjectType
	end

	return kind2.new({ name = name, fields = { _fake = { type = GraphQLString } } })
end
Stub.createNamedStub = createNamedStub

local function createStub(kind, kind2: string)
	local typeKind = kind.kind
	if typeKind == Kind.LIST_TYPE then
		return GraphQLList.new(createStub(kind.type, kind2))
	end

	if typeKind == Kind.NON_NULL_TYPE then
		return GraphQLNonNull.new(createStub(kind.type, kind2))
	end

	if kind2 == "output" then
		return createNamedStub(kind.name.value, "object")
	end

	return createNamedStub(kind.name.value, "input")
end

Stub.createStub = createStub

function Stub.isNamedStub(object): boolean
	if object.getFields ~= nil then
		local fields = object:getFields()

		for _, list in fields do
			local v = table.unpack(list)

			local field = fields[tostring(v)]
			return field.name == "_fake"
		end
	end
	return false
end

function Stub.getBuiltInForStub(p)
	local name = p.name
	if name == GraphQLInt.name then
		return GraphQLInt
	elseif name == GraphQLFloat.name then
		return GraphQLFloat
	elseif name == GraphQLString.name then
		return GraphQLString
	elseif name == GraphQLBoolean.name then
		return GraphQLBoolean
	elseif name == GraphQLID.name then
		return GraphQLID
	end
	return p
end

return Stub