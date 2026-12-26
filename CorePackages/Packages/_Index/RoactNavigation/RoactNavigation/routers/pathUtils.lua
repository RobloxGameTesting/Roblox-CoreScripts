-- 8 of 9 functions are the same as in RoactNavigation 0.5.10 (Roblox/roact-navigation, MIT) and take their names from there; others: getPathAndParamsForRoute

local routersModule = script.Parent
local RoactNavigationModule = routersModule.Parent
local Packages = RoactNavigationModule.Parent

local LuauPolyfill = require(Packages.LuauPolyfill)
local Array = LuauPolyfill.Array
local Object = LuauPolyfill.Object
local String = LuauPolyfill.String
local RegExp = require(Packages.RegExp)
local invariant = require(RoactNavigationModule.utils.invariant)
local NavigationActions = require(RoactNavigationModule.NavigationActions)
local pathToRegexpExports = require(routersModule.pathToRegexp)
local compile = pathToRegexpExports.compile
local pathToRegexp = pathToRegexpExports.pathToRegexp
local queryString = require(routersModule.queryString)
local ChildIsScreenRouterSymbol = require(routersModule:FindFirstChild("ChildIsScreenRouterSymbol.roblox"))
local NullPathSymbol = require(routersModule:FindFirstChild("NullPathSymbol.roblox"))

local decodeURIComponent = require(routersModule.decodeURIComponent)

local exports = {}

function exports.getParamsFromPath(inputParams, pathMatch, pathMatchKeys)
	local params = Array.reduce(
		Array.slice(pathMatch, 2),
		function(paramsOut, matchResult, key2)
			local key = pathMatchKeys[key2]

			if not key or key.pattern == ".*" then
				return paramsOut
			end
			local paramName = key.name

			local decodedMatchResult
			if matchResult then
				local success, result = pcall(decodeURIComponent, matchResult)
				if success then
					decodedMatchResult = result
				end
			end

			paramsOut[paramName] = decodedMatchResult or matchResult
			return paramsOut
		end,
		table.clone(inputParams)
	)
	return params
end

local function getRestOfPath(pathMatch, pathMatchKeys) -- 2 equivalent calls inferred from this helper
	return pathMatch[Array.findIndex(pathMatchKeys, function(pathMatchKey)
		return pathMatchKey.pattern == ".*"
	end) + 1]
end

local function determineDelimiter(uri, uriPrefix)
	if Array.isArray(uriPrefix) then
		if #uriPrefix == 1 then
			return uriPrefix[1]
		end
		for _, prefix in uriPrefix do
			if String.startsWith(uri, prefix) then
				return prefix
			end
		end
		return nil
	end

	return uriPrefix
end

function exports.urlToPathAndParams(url, uriPrefix)
	local searchMatch = RegExp("^(.*)\\?(.*)$"):exec(url)
	local urlWithoutQuery = if searchMatch then searchMatch[2] else url
	local query = if searchMatch then searchMatch[3] else {}
	local params = queryString.parse(query)
	local delimiter = determineDelimiter(urlWithoutQuery, uriPrefix)
	if delimiter == nil or delimiter == "" then
		delimiter = "://"
	end
	local path = string.split(urlWithoutQuery, delimiter)[2]

	if path == nil then
		path = urlWithoutQuery
	end
	if path == "/" then
		path = ""
	end
	if string.sub(path, -1, -1) == "/" then
		path = string.sub(path, 1, -2)
	end

	return {
		path = path,
		params = params,
	}
end

function exports.createPathParser(childRouters, routeConfigs, config)
	local pathConfigs = config.paths or {}
	local disableRouteNamePaths = config.disableRouteNamePaths
	local pathsByRouteNames = {}

	for routeName in childRouters do
		local pathPattern

		if pathConfigs[routeName] ~= nil then
			pathPattern = pathConfigs[routeName]
		elseif type(routeConfigs[routeName]) == "table" then
			pathPattern = routeConfigs[routeName].path
		end

		if pathPattern == nil then
			if disableRouteNamePaths then
				pathPattern = NullPathSymbol
			else
				pathPattern = routeName
			end
		end

		invariant(
			pathPattern == NullPathSymbol or type(pathPattern) == "string",
			"Route path for %s must be specified as a string, or RoactNavigation.NoPath.",
			routeName
		)

		local isPathMatchable = pathPattern ~= NullPathSymbol

		local exactReKeys = {}
		local exactRe
		if isPathMatchable then
			exactRe = pathToRegexp(pathPattern, exactReKeys)
		end
		local extendedPathReKeys = {}
		local isWildcard = pathPattern == "" or not isPathMatchable

		local extendedPathRe = pathToRegexp(
			isWildcard and "(.*)" or ("%s/(.*)"):format(pathPattern),
			extendedPathReKeys
		)

		pathsByRouteNames[routeName] = {
			exactRe = exactRe,
			exactReKeys = exactReKeys,
			extendedPathRe = extendedPathRe,
			extendedPathReKeys = extendedPathReKeys,
			isWildcard = isWildcard,
			toPath = pathPattern == NullPathSymbol and function(): string
				return ""
			end or compile(pathPattern),
		}
	end

	local paths = Object.entries(pathsByRouteNames)

	local function getActionForPathAndParams(pathToResolve, inputParams)
		if pathToResolve == nil then
			pathToResolve = ""
		end
		if inputParams == nil then
			inputParams = {}
		end

		for _, entry in paths do
			local routeName = entry[1]
			local path = entry[2]
			local exactRe = path.exactRe
			local exactReKeys = path.exactReKeys
			local extendedPathRe = path.extendedPathRe
			local extendedPathReKeys = path.extendedPathReKeys
			local childRouter = childRouters[routeName]

			local exactMatch = exactRe and exactRe:exec(pathToResolve)

			if exactMatch and exactMatch.n ~= 0 then
				local extendedMatch = extendedPathRe and extendedPathRe:exec(pathToResolve)
				local childAction

				if extendedMatch and childRouter then
					local restOfPath = getRestOfPath(extendedMatch, extendedPathReKeys) -- inferred equivalent call
					childAction = childRouter.getActionForPathAndParams(restOfPath, inputParams)
				end

				return NavigationActions.navigate({
					routeName = routeName,
					params = exports.getParamsFromPath(inputParams, exactMatch, exactReKeys),
					action = childAction,
				})
			end
		end

		for _, entry in paths do
			local routeName = entry[1]
			local path = entry[2]
			local extendedPathRe = path.extendedPathRe
			local extendedPathReKeys = path.extendedPathReKeys
			local childRouter = childRouters[routeName]
			local extendedMatch = extendedPathRe and extendedPathRe:exec(pathToResolve)

			if extendedMatch and extendedMatch.n ~= 0 then
				local restOfPath = getRestOfPath(extendedMatch, extendedPathReKeys) -- inferred equivalent call
				local childAction

				if childRouter then
					childAction = childRouter.getActionForPathAndParams(restOfPath, inputParams)
				end
				if childAction then
					return NavigationActions.navigate({
						routeName = routeName,
						params = exports.getParamsFromPath(inputParams, extendedMatch, extendedPathReKeys),
						action = childAction,
					})
				end
			end
		end

		return nil
	end

	local function getPathAndParamsForRoute(p)
		local routeName = p.routeName
		local params = p.params
		local childRouter = childRouters[routeName]
		local pathsByRouteName = pathsByRouteNames[routeName]
		local toPath = pathsByRouteName.toPath
		local exactReKeys = pathsByRouteName.exactReKeys
		local path = toPath(params)
		local params2 = {}
		if params then
			local filtered = Array.filter(Object.keys(params), function(name)
				return not Array.find(exactReKeys, function(exactReKey)
					return exactReKey.name == name
				end)
			end)
			for _, key in filtered do
				params2[key] = params[key]
			end
		end

		if childRouter and childRouter ~= ChildIsScreenRouterSymbol then
			local pathAndParams = childRouter.getPathAndParamsForState(p)
			return {
				path = if path and path ~= "" then ("%s/%s"):format(path, pathAndParams.path) else pathAndParams.path,
				params = if pathAndParams.params then Object.assign(params2, pathAndParams.params) else params2,
			}
		end

		return {
			path = path,
			params = params2,
		}
	end

	return {
		getActionForPathAndParams = getActionForPathAndParams,
		getPathAndParamsForRoute = getPathAndParamsForRoute,
	}
end

return exports