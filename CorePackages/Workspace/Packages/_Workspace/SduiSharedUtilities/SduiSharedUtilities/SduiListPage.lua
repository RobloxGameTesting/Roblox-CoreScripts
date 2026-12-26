local SduiSharedUtilities = script:FindFirstAncestor("SduiSharedUtilities")
local parent = SduiSharedUtilities.Parent

local React = require(parent.React)
local AppCommonLib = require(parent.AppCommonLib)
local AppPageShell = require(parent.AppPageShell)
local SduiCoreSystem = require(parent.SduiCoreSystem)

local SduiIntegrationTypes = require(SduiSharedUtilities.SduiIntegrationTypes)
local useComponentConfig = require(SduiSharedUtilities.hooks.useComponentConfig)
local useSduiPageListContent = require(SduiSharedUtilities.hooks.useSduiPageListContent)

local byConfigKey = {}

local function SduiListPage(props)
	local configKey = props.configKey
	local rootConfig = useComponentConfig(configKey, props.contentIdentifier)
	local ref = React.useRef(nil)
	if ref.current == nil and rootConfig ~= nil then
		ref.current = props.listContent ~= nil and props.listContent
	end
	local current = ref.current
	local v = if current ~= nil then current else byConfigKey[configKey]
	local listContent = if type(v) == "table" then v else nil

	local contentConfig = useSduiPageListContent({
		listContent = listContent,
		rootConfig = rootConfig,
		configKey = configKey,
		sduiContext = props.sduiContext,
		localAnalyticsData = props.localAnalyticsData,
		refreshSignal = props.refreshSignal,
		defaultFocusRef = props.defaultFocusRef,
	})

	if current ~= nil then
		byConfigKey[configKey] = contentConfig ~= nil and type(current) == "table" and current
	end

	local pageProps = props.pageProps
	if contentConfig ~= nil then
		pageProps = table.clone(pageProps)
		pageProps.contentConfig = contentConfig
	end
	local element = React.createElement(AppPageShell.Page, pageProps)
	return React.createElement(
		React.Fragment,
		nil,
		if contentConfig ~= nil then { List = element } else { Scroll = element }
	)
end

return SduiListPage