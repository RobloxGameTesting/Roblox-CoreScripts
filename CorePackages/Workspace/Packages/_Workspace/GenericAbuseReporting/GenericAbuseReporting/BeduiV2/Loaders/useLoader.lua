local GenericAbuseReporting = script:FindFirstAncestor("GenericAbuseReporting")
local parent = GenericAbuseReporting.Parent

local React = require(parent.React)

local LoaderContext = require(script.Parent.LoaderContext)

local function isLoadDescriptor(data): boolean -- 1 equivalent call inferred from this helper
	return typeof(data) == "table" and data["$load"] ~= nil
end

local function cacheKey(load: string, params): string
	if not params then
		return load .. "::{}"
	end
	local keys = {}
	for key in pairs(params) do
		table.insert(keys, key)
	end
	table.sort(keys)
	local texts = {}
	for _, key in ipairs(keys) do
		table.insert(texts, key .. "=" .. params[key])
	end
	return load .. "::" .. table.concat(texts, ",")
end

local function useLoader(data)
	local loaderContext = LoaderContext.useLoaderContext()
	local registryRef = loaderContext.registryRef
	local cacheRef = loaderContext.cacheRef
	local loadDescriptor = isLoadDescriptor(data) -- inferred equivalent call
	local load = if loadDescriptor then data["$load"] else nil
	local params = if loadDescriptor then data.params else nil

	local state, setState = React.useState(
		if loadDescriptor then { data = nil, loading = true, error = nil } else {
			data = data,
			loading = false,
			error = nil,
		}
	)
	local state2, setState2 = React.useState(0)

	React.useEffect(function()
		if not loadDescriptor then
			setState({ data = data, loading = false, error = nil })
			return
		end

		local entry = registryRef.current[load]
		if not entry then
			setState({
				data = nil,
				loading = false,
				error = string.format('Loader "%s" not found in registry', load),
			})
			return
		end

		local key = cacheKey(load, params)
		local data2 = cacheRef.current[key]
		if data2 then
			setState({ data = data2, loading = false, error = nil })
			return
		end

		local flag = false
		setState({ data = nil, loading = true, error = nil })

		entry.fetch(params or {})
			:andThen(function(data)
				if flag then
					return
				end
				cacheRef.current[key] = data
				setState({ data = data, loading = false, error = nil })
			end)
			:catch(function(err)
				if flag then
					return
				end
				setState({
					data = nil,
					loading = false,
					error = tostring(err),
				})
			end)

		return function()
			flag = true
		end
	end, { params, data, state2, loadDescriptor })

	local retry = React.useCallback(function()
		if not loadDescriptor then
			return
		end
		cacheRef.current[cacheKey(load, params)] = nil
		setState2(function(x)
			return x + 1
		end)
	end, { data, params, loadDescriptor })

	return {
		data = state.data,
		loading = state.loading,
		error = state.error,
		retry = retry,
	}
end

local function useListLoader(data)
	local loader = useLoader(data)

	return {
		data = loader.data,
		loading = loader.loading,
		error = loader.error,
		retry = loader.retry,
	}
end

local function useGroupedListLoader(data)
	local loader = useLoader(data)

	return {
		data = loader.data,
		loading = loader.loading,
		error = loader.error,
		retry = loader.retry,
	}
end

return {
	useLoader = useLoader,
	useListLoader = useListLoader,
	useGroupedListLoader = useGroupedListLoader,
}