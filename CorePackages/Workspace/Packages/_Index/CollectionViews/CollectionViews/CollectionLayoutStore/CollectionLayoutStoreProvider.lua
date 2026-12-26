local CollectionViews = script:FindFirstAncestor("CollectionViews")
local parent = CollectionViews.Parent
local React = require(parent.React)
local Signals = require(parent.Signals)

local CollectionViewTypes = require(CollectionViews.CollectionViewTypes)
local CollectionLayoutStoreContext = require(script.Parent.CollectionLayoutStoreContext)
local createCollectionLayoutStore = require(script.Parent.createCollectionLayoutStore)
local getMainCollectionLayoutStore = require(script.Parent.getMainCollectionLayoutStore)

local function CollectionLayoutStoreProvider(props)
	local v, fn = React.useMemo(function()
		return Signals.createSignal(0)
	end, {})

	React.useEffect(function()
		local container = props.container
		if not container then
			return
		end
		fn(container.AbsoluteSize.X)
		local absoluteSizeChangedConnection = container:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
			fn(container.AbsoluteSize.X)
		end)
		return function()
			absoluteSizeChangedConnection:Disconnect()
		end
	end, { props.container })

	local collectionLayoutStore = React.useMemo(function()
		return createCollectionLayoutStore(v, getMainCollectionLayoutStore(false))
	end, { v })

	return React.createElement(CollectionLayoutStoreContext.Provider, {
		value = collectionLayoutStore,
	}, props.children)
end

return CollectionLayoutStoreProvider