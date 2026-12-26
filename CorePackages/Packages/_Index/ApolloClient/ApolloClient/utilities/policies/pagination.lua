-- 12 of 12 functions are the same as in ApolloClient 0.3.13 (Roblox/apollo-client-lua, MIT) and take their names from there

local exports = {}

local srcWorkspace = script.Parent.Parent.Parent
local rootWorkspace = srcWorkspace.Parent
local LuauPolyfill = require(rootWorkspace.LuauPolyfill)
local Boolean = LuauPolyfill.Boolean
local Array = LuauPolyfill.Array
local Object = LuauPolyfill.Object

local function __rest(obj, props)
	local removed = {}
	Array.forEach(props, function(key)
		removed[key] = Object.None
	end)
	return Object.assign({}, obj, removed)
end

local cacheModule = require(script.Parent.Parent.Parent.cache.inmemory.policies_types)

local storeUtilsModule = require(script.Parent.Parent.graphql.storeUtils)

local mergeDeep = require(script.Parent.Parent.common.mergeDeep).mergeDeep

local getExtras
local makeEmptyData
local notExtras

function exports.concatPagination(keyArgs)
	if keyArgs == nil then
		keyArgs = false
	end
	return {
		keyArgs = keyArgs,
		merge = function(_self, existing, incoming)
			return if existing then Array.concat(existing, incoming) else incoming
		end,
	}
end

function exports.offsetLimitPagination(keyArgs)
	if keyArgs == nil then
		keyArgs = false
	end

	return {
		keyArgs = keyArgs,
		merge = function(_self, existing, incoming, ref)
			local args = ref.args

			local merged = if existing ~= nil then Array.slice(existing, 1) else {}

			if args ~= nil then
				local offset = if args.offset == nil then 0 else args.offset

				for i = 1, #incoming do
					merged[offset + i] = incoming[i]
				end
			else
				merged = Array.concat(merged, incoming)
			end
			return merged
		end,
	}
end

function exports.relayStylePagination(keyArgs)
	if keyArgs == nil then
		keyArgs = false
	end

	return {
		keyArgs = keyArgs,
		read = function(_self, existing_, ref)
			if not existing_ then
				return
			end

			local edges = {}
			local firstEdgeCursor = ""
			local lastEdgeCursor = ""

			Array.forEach(existing_.edges, function(edge)
				if ref:canRead(ref:readField("node", edge)) then
					table.insert(edges, edge)
					if edge.cursor then
						firstEdgeCursor = Boolean.toJSBoolean(firstEdgeCursor) and firstEdgeCursor or edge.cursor or ""

						lastEdgeCursor = Boolean.toJSBoolean(edge.cursor) and edge.cursor or lastEdgeCursor
					end
				end
			end)

			local ref_ = existing_.pageInfo
			local startCursor = ref_ and ref_.startCursor
			local endCursor = ref_ and ref_.endCursor

			return Object.assign(
				{},
				getExtras(existing_),
				{
					edges = edges,
					pageInfo = Object.assign(
						{},
						existing_.pageInfo,
						{
							startCursor = Boolean.toJSBoolean(startCursor) and startCursor or firstEdgeCursor,
							endCursor = Boolean.toJSBoolean(endCursor) and endCursor or lastEdgeCursor,
						}
					),
				}
			)
		end,

		merge = function(_self, existing_, incoming, ref)
			if existing_ == nil then
				existing_ = makeEmptyData()
			end

			local args = ref.args

			local incomingEdges = if incoming.edges
				then Array.map(incoming.edges, function(edge)
					local edge_ = Object.assign({ cursor = "" }, edge)
					if ref:isReference(edge_) then
						edge_.cursor = ref:readField("cursor", edge_)
					end
					return edge_
				end)
				else {}

			if incoming.pageInfo then
				local pageInfo = incoming.pageInfo
				local startCursor, endCursor = pageInfo.startCursor, pageInfo.endCursor
				local firstEdge = incomingEdges[1]
				local lastEdge = incomingEdges[#incomingEdges]

				if firstEdge and startCursor then
					firstEdge.cursor = startCursor
				end
				if lastEdge and endCursor then
					lastEdge.cursor = endCursor
				end

				local firstCursor = firstEdge and firstEdge.cursor

				if firstCursor and not startCursor then
					incoming = mergeDeep(incoming, { pageInfo = { startCursor = firstCursor } })
				end

				local lastCursor = lastEdge and lastEdge.cursor

				if lastCursor and not endCursor then
					incoming = mergeDeep(incoming, { pageInfo = { endCursor = lastCursor } })
				end
			end

			local prefix = existing_.edges
			local suffix = {}

			if args ~= nil and args.after then
				local index = Array.findIndex(prefix, function(p)
					return p.cursor == args.after
				end)

				if index >= 1 then
					prefix = Array.slice(prefix, 1, index + 1)
				end
			elseif args ~= nil and Boolean.toJSBoolean(args.before) then
				local index = Array.findIndex(prefix, function(p)
					return p.cursor == args.before
				end)
				suffix = if index < 0 then prefix else Array.slice(prefix, index)

				prefix = {}
			elseif Boolean.toJSBoolean(incoming.edges) then
				prefix = {}
			end

			local edges = Array.concat(prefix, incomingEdges, suffix)

			local pageInfo = Object.assign(
				{},
				incoming.pageInfo,
				existing_.pageInfo
			)

			if incoming.pageInfo then
				local ref_ = incoming.pageInfo

				local hasPreviousPage = ref_.hasPreviousPage
				local hasNextPage = ref_.hasNextPage
				local startCursor = ref_.startCursor
				local endCursor = ref_.endCursor
				local extras = Object.assign({}, ref_, {
					hasPreviousPage = Object.None,
					hasNextPage = Object.None,
					startCursor = Object.None,
					endCursor = Object.None,
				})

				Object.assign(pageInfo, extras)

				if not Boolean.toJSBoolean(#prefix) then
					if hasPreviousPage ~= nil then
						pageInfo.hasPreviousPage = hasPreviousPage
					end
					if startCursor ~= nil then
						pageInfo.startCursor = startCursor
					end
				end

				if not Boolean.toJSBoolean(#suffix) then
					if hasNextPage ~= nil then
						pageInfo.hasNextPage = hasNextPage
					end
					if endCursor ~= nil then
						pageInfo.endCursor = endCursor
					end
				end
			end

			return Object.assign({}, getExtras(existing_), getExtras(incoming), { edges = edges, pageInfo = pageInfo })
		end,
	}
end

function getExtras(obj)
	return __rest(obj, notExtras)
end
notExtras = { "edges", "pageInfo" }

function makeEmptyData()
	return {
		edges = {},
		pageInfo = { hasPreviousPage = false, hasNextPage = true, startCursor = "", endCursor = "" },
	}
end

return exports