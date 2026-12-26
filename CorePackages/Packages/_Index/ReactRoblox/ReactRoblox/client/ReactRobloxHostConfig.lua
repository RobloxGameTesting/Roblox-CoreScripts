-- 14 of 15 functions are the same as in ReactRoblox 17.3.14 (Roblox/react-luau, MIT) and take their names from there; others: the main chunk

local function unimplemented(message: string) -- 11 equivalent calls inferred from this helper
	print("!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!")
	print("!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!")
	print("UNIMPLEMENTED ERROR: " .. tostring(message))
	error("FIXME (roblox): " .. message .. " is unimplemented", 2)
end

local CollectionService = game:GetService("CollectionService")
local Package = script.Parent.Parent.Parent
local ReactGlobals = require(Package.ReactGlobals)
local LuauPolyfill = require(Package.LuauPolyfill)
local inspect = LuauPolyfill.util.inspect
local console = require(Package.Shared).console
local Object = LuauPolyfill.Object
local setTimeout = LuauPolyfill.setTimeout
local clearTimeout = LuauPolyfill.clearTimeout

local ReactRobloxHostTypesroblox = require(script.Parent["ReactRobloxHostTypes.roblox"])

local ReactRobloxComponentTree = require(script.Parent.ReactRobloxComponentTree)
local precacheFiberNode = ReactRobloxComponentTree.precacheFiberNode
local uncacheFiberNode = ReactRobloxComponentTree.uncacheFiberNode
local updateFiberProps = ReactRobloxComponentTree.updateFiberProps

local ReactRobloxComponent = require(script.Parent.ReactRobloxComponent)

local setInitialProperties = ReactRobloxComponent.setInitialProperties
local diffProperties = ReactRobloxComponent.diffProperties
local updateProperties = ReactRobloxComponent.updateProperties
local cleanupHostComponent = ReactRobloxComponent.cleanupHostComponent

local ReactFeatureFlags = require(Package.Shared).ReactFeatureFlags

local enableCreateEventHandleAPI = ReactFeatureFlags.enableCreateEventHandleAPI

local function recursivelyUncacheFiberNode(node) -- 1 equivalent call inferred from this helper
	if typeof(node) ~= "Instance" then
		return
	end

	uncacheFiberNode(node)

	for _, child in node:GetDescendants() do
		uncacheFiberNode(child)
	end
end

local exports = {}
Object.assign(exports, require(Package.Shared).ReactFiberHostConfig.WithNoPersistence)

function exports.getRootHostContext(instance)
	return instance.ClassName
end

function exports.getChildHostContext(p, _: string, _)
	return p
end

function exports.getPublicInstance(value)
	return value
end

function exports.prepareForCommit(containerInfo)
	if enableCreateEventHandleAPI then
		unimplemented("enableCreateEventHandleAPI") -- inferred equivalent call
	end

	return nil
end

function exports.beforeActiveInstanceBlur()
	if enableCreateEventHandleAPI then
		unimplemented("enableCreateEventHandleAPI") -- inferred equivalent call
	end
end

function exports.afterActiveInstanceBlur()
	if enableCreateEventHandleAPI then
		unimplemented("enableCreateEventHandleAPI") -- inferred equivalent call
	end
end

function exports.resetAfterCommit(_) end

function exports.createInstance(type_: string, props, rootContainerInstance, hostContext, internalInstanceHandle)
	local domElement = Instance.new(type_)

	if internalInstanceHandle.key then
		domElement.Name = internalInstanceHandle.key
	else
		local currentHandle = internalInstanceHandle.return_
		while currentHandle do
			if currentHandle.key then
				domElement.Name = currentHandle.key
				break
			end
			currentHandle = currentHandle.return_
		end
	end

	precacheFiberNode(internalInstanceHandle, domElement)
	updateFiberProps(domElement, props)

	return domElement
end

function exports.appendInitialChild(parent, p)
	p.Parent = parent
end

function exports.finalizeInitialChildren(domElement, type_: string, props, rootContainerInstance, hostContext): boolean
	setInitialProperties(domElement, type_, props, rootContainerInstance)
	return false
end

function exports.prepareUpdate(domElement, type_: string, oldProps, newProps, rootContainerInstance, hostContext)
	return diffProperties(domElement, type_, oldProps, newProps, rootContainerInstance)
end

function exports.shouldSetTextContent(_: string, _): boolean
	return false
end

function exports.createTextInstance(text: string, rootContainerInstance, hostContext, internalInstanceHandle)
	unimplemented("createTextInstance") -- inferred equivalent call

	return nil
end

exports.isPrimaryRenderer = true
exports.warnsIfNotActing = true

exports.scheduleTimeout = setTimeout
exports.cancelTimeout = clearTimeout
exports.noTimeout = -1

exports.supportsMutation = true

exports.supportsChildOrdering = false

function exports.commitMount(_, _: string, _, _)
	unimplemented("commitMount") -- inferred equivalent call
end

function exports.commitUpdate(domElement, updatePayload, type_: string, oldProps, newProps, internalInstanceHandle)
	updateFiberProps(domElement, newProps)

	updateProperties(domElement, updatePayload, oldProps)
end

local function checkTags(instance)
	if typeof(instance) ~= "Instance" then
		console.warn("Could not check tags on non-instance %s.", inspect(instance))
		return
	end
	if not instance:IsDescendantOf(game) and #CollectionService:GetTags(instance) > 0 then
		console.warn(
			"Tags applied to orphaned %s \"%s\" cannot be accessed via CollectionService:GetTagged. If you're relying on tag behavior in a unit test, consider mounting your test root into the DataModel.",
			instance.ClassName,
			instance.Name
		)
	end
end

function exports.appendChild(parentInstance, child)
	child.Parent = parentInstance

	if ReactGlobals.__DEV__ then
		checkTags(child)
	end
end

function exports.appendChildToContainer(parentInstance, child)
	exports.appendChild(parentInstance, child)
end

function exports.insertBefore(parentInstance, child, _beforeChild)
	child.Parent = parentInstance

	if ReactGlobals.__DEV__ then
		checkTags(child)
	end
end

function exports.insertInContainerBefore(container, child, beforeChild)
	exports.insertBefore(container, child, beforeChild)
end

function exports.removeChild(_parentInstance, child)
	recursivelyUncacheFiberNode(child) -- inferred equivalent call

	cleanupHostComponent(child)

	child.Parent = nil

	child:Destroy()
end

function exports.removeChildFromContainer(_parentInstance, child)
	exports.removeChild(_parentInstance, child)
end

function exports.clearSuspenseBoundary(_, _)
	unimplemented("clearSuspenseBoundary") -- inferred equivalent call
end

function exports.clearSuspenseBoundaryFromContainer(_, _)
	unimplemented("clearSuspenseBoundaryFromContainer") -- inferred equivalent call
end

function exports.hideInstance(_)
	unimplemented("hideInstance") -- inferred equivalent call
end

function exports.hideTextInstance(_)
	unimplemented("hideTextInstance") -- inferred equivalent call
end

function exports.unhideInstance(_, _)
	unimplemented("unhideInstance") -- inferred equivalent call
end

function exports.unhideTextInstance(_, _: string)
	unimplemented("unhideTextInstance") -- inferred equivalent call
end

function exports.clearContainer(container)
	for _, child in container:GetChildren() do
		exports.removeChild(container, child)
	end
end

function exports.preparePortalMount(_) end

return exports