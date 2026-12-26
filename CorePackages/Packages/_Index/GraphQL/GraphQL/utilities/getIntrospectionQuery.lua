-- 1 of 2 functions is the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and takes its names from there; others: the main chunk

local parent = script.Parent.Parent.Parent
local LuauPolyfill = require(parent.LuauPolyfill)
local Object = LuauPolyfill.Object

local directiveLocation = require(script.Parent.Parent.language.directiveLocation)

function getIntrospectionQuery(options): string
	local optionsWithDefault = Object.assign({
		descriptions = true,
		specifiedByUrl = false,
		directiveIsRepeatable = false,
		schemaDescription = false,
		inputValueDeprecation = false,
	}, options)

	local descriptions = optionsWithDefault.descriptions and "description" or ""
	local specifiedByUrl = optionsWithDefault.specifiedByUrl and "specifiedByUrl" or ""
	local directiveIsRepeatable = optionsWithDefault.directiveIsRepeatable and "isRepeatable" or ""

	local schemaDescription = if optionsWithDefault.schemaDescription then descriptions else ""

	local function inputDeprecation(input) -- 5 equivalent calls inferred from this helper
		return if optionsWithDefault.inputValueDeprecation then input else ""
	end

	return ("\n    query IntrospectionQuery {\n      __schema {\n        %s\n        queryType { name }\n        mutationType { name }\n        subscriptionType { name }\n        types {\n          ...FullType\n        }\n        directives {\n          name\n          %s\n          %s\n          locations\n          args%s {\n            ...InputValue\n          }\n        }\n      }\n    }\n\n    fragment FullType on __Type {\n      kind\n      name\n      %s\n      %s\n      fields(includeDeprecated: true) {\n        name\n        %s\n        args%s {\n          ...InputValue\n        }\n        type {\n          ...TypeRef\n        }\n        isDeprecated\n        deprecationReason\n      }\n      inputFields%s {\n        ...InputValue\n      }\n      interfaces {\n        ...TypeRef\n      }\n      enumValues(includeDeprecated: true) {\n        name\n        %s\n        isDeprecated\n        deprecationReason\n      }\n      possibleTypes {\n        ...TypeRef\n      }\n    }\n\n    fragment InputValue on __InputValue {\n      name\n      %s\n      type { ...TypeRef }\n      defaultValue\n      %s\n      %s\n    }\n\n    fragment TypeRef on __Type {\n      kind\n      name\n      ofType {\n        kind\n        name\n        ofType {\n          kind\n          name\n          ofType {\n            kind\n            name\n            ofType {\n              kind\n              name\n              ofType {\n                kind\n                name\n                ofType {\n                  kind\n                  name\n                  ofType {\n                    kind\n                    name\n                  }\n                }\n              }\n            }\n          }\n        }\n      }\n    }\n  "):format(
		schemaDescription,
		descriptions,
		directiveIsRepeatable,
		inputDeprecation("(includeDeprecated: true)"), -- inferred equivalent call
		descriptions,
		specifiedByUrl,
		descriptions,
		inputDeprecation("(includeDeprecated: true)"), -- inferred equivalent call
		inputDeprecation("(includeDeprecated: true)"), -- inferred equivalent call
		descriptions,
		descriptions,
		inputDeprecation("isDeprecated"), -- inferred equivalent call
		inputDeprecation("deprecationReason") -- inferred equivalent call
	)
end

return { getIntrospectionQuery = getIntrospectionQuery }