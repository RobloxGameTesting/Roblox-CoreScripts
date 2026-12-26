local CorePackages = game:GetService("CorePackages")

local Roact = require(CorePackages.Packages.Roact)

local LayoutValuesContext = require(script.Parent.LayoutValuesContext)

local function layoutValuesProvider(p)
	return Roact.createElement(
		LayoutValuesContext.Provider,
		{ value = p.layoutValues },
		Roact.oneChild(p[Roact.Children])
	)
end

local function withLayoutValues(render)
	assert(type(render) == "function", "Expect withLayoutValues callback to be a function.")
	return Roact.createElement(LayoutValuesContext.Consumer, { render = render })
end

return {
	Provider = layoutValuesProvider,
	Consumer = LayoutValuesContext.Consumer,
	WithLayoutValues = withLayoutValues,
}