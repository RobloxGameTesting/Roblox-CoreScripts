-- 2 of 3 functions are the same as in ApolloClient 0.3.13 (Roblox/apollo-client-lua, MIT) and take their names from there; others: the main chunk

local UseMutation = {}

local parent = script.Parent.Parent.Parent
local parent2 = parent.Parent
local LuauPolyfill = require(parent2.LuauPolyfill)
local Object = LuauPolyfill.Object

local core = require(script.Parent.Parent.Parent.core)

local React = require(parent2.React)
local useContext = React.useContext
local useState = React.useState
local useRef = React.useRef
local useEffect = React.useEffect
local GraphQL = require(parent2.GraphQL)

local typedDocumentNode = require(parent.jsutils.typedDocumentNode)

local types = require(script.Parent.Parent.types.types)

local data = require(script.Parent.Parent.data)
local MutationData = data.MutationData

local getApolloContext = require(script.Parent.Parent.context).getApolloContext

function UseMutation.useMutation(mutation, options)
	local context = useContext(getApolloContext())
	local result, setResult = useState({ called = false, loading = false })

	local updatedOptions =
		if options then Object.assign({}, options, { mutation = mutation }) else { mutation = mutation }

	local mutationDataRef = useRef(nil)
	local function getMutationDataRef()
		if not mutationDataRef.current then
			mutationDataRef.current = MutationData.new({
				options = updatedOptions,
				context = context,
				result = result,
				setResult = function(_, result)
					setResult(result)
					return nil
				end,
			})
		end

		return mutationDataRef.current
	end

	local mutationData = getMutationDataRef()
	mutationData:setOptions(updatedOptions)
	mutationData.context = context

	useEffect(function()
		return mutationData:afterExecute()
	end)

	return mutationData:execute(result)
end

return UseMutation