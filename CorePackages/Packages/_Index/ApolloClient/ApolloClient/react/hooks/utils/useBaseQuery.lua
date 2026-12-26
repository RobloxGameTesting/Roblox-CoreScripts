-- 4 of 5 functions are the same as in ApolloClient 0.3.13 (Roblox/apollo-client-lua, MIT) and take their names from there; others: the main chunk

local UseBaseQuery = {}
local parent = script.Parent.Parent.Parent.Parent
local parent2 = parent.Parent
local Promise = require(parent2.Promise)
local LuauPolyfill = require(parent2.LuauPolyfill)
local Boolean, Object = LuauPolyfill.Boolean, LuauPolyfill.Object

local React = require(parent2.React)
local useContext = React.useContext
local useEffect = React.useEffect
local useReducer = React.useReducer
local useRef = React.useRef

local GraphQL = require(parent2.GraphQL)

local typedDocumentNode = require(parent.jsutils.typedDocumentNode)

local types = require(script.Parent.Parent.Parent.types.types)

local data = require(script.Parent.Parent.Parent.data)
local QueryData = data.QueryData

local useDeepMemo = require(script.Parent.useDeepMemo).useDeepMemo
local core = require(script.Parent.Parent.Parent.Parent.core)

local getApolloContext = require(script.Parent.Parent.Parent.context).getApolloContext

local useAfterFastRefresh = require(script.Parent.useAfterFastRefresh).useAfterFastRefresh

local NIL = { __value = "nil placeholder" }

function UseBaseQuery.useBaseQuery(query, options, lazy: boolean?)
	if lazy == nil then
		lazy = false
	end
	local context = useContext(getApolloContext())

	local tick, forceUpdate = useReducer(function(x: number)
		return x + 1
	end, 0)
	local updatedOptions = Boolean.toJSBoolean(options) and Object.assign({}, options, { query = query })
		or { query = query }
	local queryDataRef = useRef(nil)
	local queryData
	local current = queryDataRef.current
	if not current then
		queryDataRef.current = QueryData.new({
			options = updatedOptions,
			context = context,
			onNewData = function(_self)
				if Boolean.toJSBoolean(queryData:ssrInitiated()) then
					forceUpdate(nil)
				else
					Promise.delay(0):andThen(function()
						if queryDataRef.current ~= nil and queryDataRef.current.isMounted then
							return forceUpdate(nil)
						end
					end)
				end
			end,
		})

		current = queryDataRef.current
	end

	queryData = current

	queryData:setOptions(updatedOptions)
	queryData.context = context

	local memo = {
		options = Object.assign({}, updatedOptions, { onError = Object.None, onCompleted = Object.None }),
		context = context,
		tick = tick,
	}

	local result = useDeepMemo(function()
		if lazy then
			return queryData:executeLazy()
		end
		return queryData:execute()
	end, memo)

	local queryResult = if lazy then result[2] else result

	if _G.__DEV__ then
		useAfterFastRefresh(forceUpdate)
	end

	useEffect(function()
		return function()
			queryData:cleanup()

			queryDataRef.current = nil
		end
	end, {})

	useEffect(function()
		return queryData:afterExecute({ lazy = lazy })
	end, {
		queryResult.loading ~= nil and queryResult.loading or NIL,
		queryResult.networkStatus ~= nil and queryResult.networkStatus or NIL,
		queryResult.error ~= nil and queryResult.error or NIL,

		queryResult.data ~= nil and queryResult.data or NIL,
	})
	return result
end

return UseBaseQuery