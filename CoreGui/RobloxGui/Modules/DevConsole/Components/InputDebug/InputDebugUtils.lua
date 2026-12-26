local list = { "left", "right", "middle" }
local list2 = {
	"A",
	"B",
	"X",
	"Y",
	"Back",
	"Guide",
	"Start",
	"L3",
	"R3",
	"LB",
	"RB",
	"Up",
	"Down",
	"Left",
	"Right",
	"Misc",
}

local InputDebugUtils = {}

function InputDebugUtils.classifyDevice(item): string
	local usagePage = item.usagePage
	local usage = item.usage
	if usagePage == 1 then
		if usage == 6 or usage == 7 then
			return "keyboards"
		elseif usage == 1 or usage == 2 then
			return "mice"
		elseif usage == 4 or usage == 5 then
			return "gamepads"
		end
	end
	return "other"
end

function InputDebugUtils.groupDevices(list)
	local dict = {
		keyboards = {},
		mice = {},
		gamepads = {},
		other = {},
	}
	for _, item in ipairs(list) do
		table.insert(dict[InputDebugUtils.classifyDevice(item)], item)
	end
	return dict
end

function InputDebugUtils.formatHex16(id: number?): string
	return string.format("0x%04X", id or 0)
end

function InputDebugUtils.formatHidUsage(hidUsage: number?): string
	local hidUsage2 = hidUsage or 0
	return string.format("0x%02X (%d)", hidUsage2, hidUsage2)
end

function InputDebugUtils.formatDeviceName(source)
	if source and source.deviceName and source.deviceName ~= "" then
		return source.deviceName
	end
	return "Unknown"
end

function InputDebugUtils.formatSources(sources): string
	if type(sources) ~= "table" or #sources == 0 then
		return "Unknown"
	end
	local formattedDeviceNames = {}
	for _, source in ipairs(sources) do
		table.insert(formattedDeviceNames, InputDebugUtils.formatDeviceName(source))
	end
	return table.concat(formattedDeviceNames, ", ")
end

local function formatButtons(buttons, dict): string
	if type(buttons) ~= "table" then
		return ""
	end
	local list = {}
	for i, button in ipairs(buttons) do
		local v = dict[i] or tostring(i)
		if button then
			table.insert(list, string.format("[%s]", v))
		else
			table.insert(list, v)
		end
	end
	return table.concat(list, " ")
end

function InputDebugUtils.formatMouseButtons(buttons)
	return formatButtons(buttons, list)
end

function InputDebugUtils.formatGamepadButtons(buttons)
	return formatButtons(buttons, list2)
end

local function formatDeviceCells(device, showUsage: boolean)
	local list = {
		device.product or "",
		device.manufacturer or "",
		InputDebugUtils.formatHex16(device.vendorId),
		InputDebugUtils.formatHex16(device.productId),
	}
	if showUsage then
		table.insert(list, tostring(device.usagePage or 0))
		table.insert(list, tostring(device.usage or 0))
	end
	return list
end

local list3 = { "Product", "Manufacturer", "Vendor ID", "Product ID" }
local list4 = { "Product", "Manufacturer", "Vendor ID", "Product ID", "Usage Page", "Usage" }
local keyHeaders = { "Key Name", "HID Usage", "Press Count", "Source Device(s)" }
local mouseHeaders = { "Device", "Delta", "Scroll", "Buttons" }
local gamepadHeaders = { "Device", "Vendor ID", "Product ID", "Left Stick", "Right Stick", "Triggers", "Buttons" }

local function mapDeviceRows(devices, showUsage: boolean)
	local formattedDeviceCells = {}
	for _, device in ipairs(devices) do
		table.insert(formattedDeviceCells, formatDeviceCells(device, showUsage))
	end
	return formattedDeviceCells
end

function InputDebugUtils.buildEnumerationDisplay(list)
	local groupDevices = InputDebugUtils.groupDevices(list)
	local function section(title: string, devices, showUsage: boolean) -- 4 equivalent calls inferred from this helper
		return {
			title = title,
			emptyText = "None",
			showUsage = showUsage,
			devices = devices,
			headers = if showUsage then list4 else list3,
			rows = mapDeviceRows(devices, showUsage),
		}
	end
	return {
		header = string.format("Connected HID Devices: %d", #list),
		sections = {
			section("Keyboards", groupDevices.keyboards, false), -- inferred equivalent call
			section("Mice", groupDevices.mice, false), -- inferred equivalent call
			section("Gamepads", groupDevices.gamepads, false), -- inferred equivalent call
			section("Other Devices", groupDevices.other, true), -- inferred equivalent call
		},
	}
end

function InputDebugUtils.buildInspectionDisplay(list, list5, list6)
	local keyRows = {}
	for _, item in ipairs(list) do
		table.insert(keyRows, {
			item.keyName or "Unknown",
			InputDebugUtils.formatHidUsage(item.hidUsage),
			tostring(item.pressCount or 0),
			InputDebugUtils.formatSources(item.sources),
		})
	end

	local mouseRows = {}
	for _, item in ipairs(list5) do
		table.insert(mouseRows, {
			InputDebugUtils.formatDeviceName(item.source),
			string.format("(%d, %d)", item.deltaX or 0, item.deltaY or 0),
			string.format("(%d, %d)", item.scrollDeltaX or 0, item.scrollDeltaY or 0),
			InputDebugUtils.formatMouseButtons(item.buttons),
		})
	end

	local gamepadRows = {}
	for _, item in ipairs(list6) do
		table.insert(gamepadRows, {
			InputDebugUtils.formatDeviceName(item.source),
			InputDebugUtils.formatHex16(item.vendorId),
			InputDebugUtils.formatHex16(item.productId),
			string.format("(%d, %d)", item.leftX or 0, item.leftY or 0),
			string.format("(%d, %d)", item.rightX or 0, item.rightY or 0),
			string.format("L=%d  R=%d", item.triggerLeft or 0, item.triggerRight or 0),
			InputDebugUtils.formatGamepadButtons(item.buttons),
		})
	end

	return {
		keysPressed = string.format("Keys pressed: %d", #list),
		keyEmptyText = "No keys pressed",
		keyHeaders = keyHeaders,
		keyRows = keyRows,
		miceEmptyText = "No mouse activity",
		mouseHeaders = mouseHeaders,
		mouseRows = mouseRows,
		gamepadsEmptyText = "No gamepads connected",
		gamepadHeaders = gamepadHeaders,
		gamepadRows = gamepadRows,
	}
end

function InputDebugUtils.deepEqual(a, b): boolean
	if a == b then
		return true
	end
	if type(a) ~= "table" or type(b) ~= "table" then
		return false
	end

	for k, value in pairs(a) do
		if not InputDebugUtils.deepEqual(value, b[k]) then
			return false
		end
	end
	for k in pairs(b) do
		if a[k] == nil then
			return false
		end
	end
	return true
end

return InputDebugUtils