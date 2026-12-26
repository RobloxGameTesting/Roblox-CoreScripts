-- 5 of 6 functions are the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and take their names from there; others: the main chunk

local Package = script.Parent.Parent
local parent = Package.Parent

local LuauPolyfill = require(parent.LuauPolyfill)
local Array = LuauPolyfill.Array
local Set = LuauPolyfill.Set

local ObjMap = require(Package.jsutils.ObjMap)

local ast = require(Package.language.ast)

local Kind = require(Package.language.kinds).Kind
local visit = require(Package.language.visitor).visit

local collectDependencies
local collectTransitiveDependencies

local function separateOperations(documentAST)
	local operations = {}
	local depGraph = {}

	for _, definitionNode in pairs(documentAST.definitions) do
		local definitionNodeKind = definitionNode.kind
		if definitionNodeKind == Kind.OPERATION_DEFINITION then
			table.insert(operations, definitionNode)
		elseif definitionNodeKind == Kind.FRAGMENT_DEFINITION then
			depGraph[definitionNode.name.value] = collectDependencies(definitionNode.selectionSet)
		end
	end

	local separatedDocumentASTs = {}
	for _, operation in pairs(operations) do
		local dependencies = Set.new()

		for _, fragmentName in pairs(collectDependencies(operation.selectionSet)) do
			collectTransitiveDependencies(dependencies, depGraph, fragmentName)
		end

		local operationName = operation.name and operation.name.value or ""

		separatedDocumentASTs[operationName] = {
			kind = Kind.DOCUMENT,
			definitions = Array.filter(documentAST.definitions, function(node)
				return node == operation or node.kind == Kind.FRAGMENT_DEFINITION and dependencies:has(node.name.value)
			end),
		}
	end

	return separatedDocumentASTs
end

function collectTransitiveDependencies(collected, depGraph, fromName: string)
	if not collected:has(fromName) then
		collected:add(fromName)

		local immediateDeps = depGraph[fromName]
		if immediateDeps ~= nil then
			for key, toName in pairs(immediateDeps) do
				collectTransitiveDependencies(collected, depGraph, toName)
			end
		end
	end
end

function collectDependencies(selectionSet)
	local dependencies = {}

	visit(selectionSet, {
		FragmentSpread = function(_self, node)
			table.insert(dependencies, node.name.value)
		end,
	})

	return dependencies
end

return { separateOperations = separateOperations }