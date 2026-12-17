--#region UI (KeliBuild Repurposed Leny-UI - Self-Contained Modules)
local Players = cloneref(game:GetService("Players"))
local RunService = cloneref(game:GetService("RunService"))
local UserInputService = cloneref(game:GetService("UserInputService"))
local HttpService = cloneref(game:GetService("HttpService"))
local TextService = cloneref(game:GetService("TextService"))

if getgenv().PreviousUi then
	if getgenv().OldConnections then
		for _, conn in next, getgenv().OldConnections do
			pcall(function()
				conn:Disconnect()
			end)
		end
	end

	task.wait(0.1)

	pcall(function()
		getgenv().PreviousUi:Destroy()
	end)
end

local ScreenGui

pcall(function()
	ScreenGui = game:GetObjects("rbxassetid://99852798675591")[1]
end)

if not ScreenGui then
	pcall(function()
		ScreenGui = game:GetService("InsertService"):LoadLocalAsset("rbxassetid://99852798675591")
	end)
end

assert(ScreenGui, "KeliBuild UI: failed to load base ScreenGui asset (99852798675591)")
ScreenGui.Enabled = false

if RunService:IsStudio() then
	ScreenGui.Parent = game.StarterGui
else
	ScreenGui.Parent = (gethui and gethui()) or cloneref(game:GetService("CoreGui"))
end

getgenv().PreviousUi = ScreenGui

local Library = {
	sizeX = 800,
	sizeY = 600,
	tabSizeX = 200,

	dragging = false,
	sliderDragging = false,
	firstTabDebounce = false,
	firstSubTabDebounce = false,
	processedEvent = false,
	managerCreated = false,
	lineIndex = 0,

	Connections = {},
	Addons = {},
	Exclusions = {},
	SectionFolder = {
		Left = {},
		Right = {},
	},
	Flags = {
		Toggle = {},
		Slider = {},
		TextBox = {},
		Keybind = {},
		Dropdown = {},
		ColorPicker = {},
	},
	Theme = {},
	DropdownSizes = {},
}

Library.__index = Library

getgenv().OldConnections = Library.Connections
shared.Flags = Library.Flags

local Connections = Library.Connections
local Exclusions = Library.Exclusions

local function ensureFolder(path)
	if typeof(isfolder) == "function" and typeof(makefolder) == "function" then
		pcall(function()
			if not isfolder(path) then
				makefolder(path)
			end
		end)
	end
end

ensureFolder("CachedElements")
ensureFolder("KeliBuild")

local scriptData = {
	["Utility.lua"] = [[
local Utility, TweenService, UserInputService = {}, game:GetService("TweenService"), game:GetService("UserInputService")

function Utility:tween(object, properties, duration, easingStyle, easingDirection)
	return TweenService:Create(
		object,
		TweenInfo.new(duration or 0.3, Enum.EasingStyle[easingStyle or "Circular"], Enum.EasingDirection[easingDirection or "Out"]),
		properties
	)
end

function Utility:lookBeforeChildOfObject(indexFromLoop, object, specifiedObjectName)
	local Object = object:GetChildren()[indexFromLoop - 1]
	return Object and Object.Name == specifiedObjectName, Object
end

function Utility:validateOptions(options, defaults)
	assert(type(options) == "table", "Expected options to be a table")
	for key, value in pairs(defaults) do
		options[key] = options[key] or value.Default
		assert(typeof(options[key]) == value.ExpectedType, "Expected '" .. key .. "' to be a " .. value.ExpectedType)
	end
end

function Utility:validateContext(context)
	assert(type(context) == "table", "Expected context to be a table")
	for key, tbl in pairs(context) do
		assert(typeof(tbl.Value) == tbl.ExpectedType, "Expected '" .. key .. "' to be a " .. tbl.ExpectedType)
		context[key] = tbl.Value
	end
	return context
end

function Utility:getTransparentObjects(objects)
	local TransparentObjects = {}
	for _, object in ipairs(objects:GetDescendants()) do
		if object.Name ~= "CurrentValueLabel" and object.Name ~= "Checkmark" then
			local hasBg, bgVal = pcall(function() return object.BackgroundTransparency end)
			local hasTxt, txtVal = pcall(function() return object.TextTransparency end)
			local hasImg, imgVal = pcall(function() return object.ImageTransparency end)
			if hasBg and bgVal <= 0.1 then
				table.insert(TransparentObjects, { object = object, property = "BackgroundTransparency" })
			end
			if hasTxt and txtVal <= 0.1 then
				table.insert(TransparentObjects, { object = object, property = "TextTransparency" })
			end
			if hasImg and imgVal <= 0.1 then
				table.insert(TransparentObjects, { object = object, property = "ImageTransparency" })
			end
		end
	end
	return TransparentObjects
end

function Utility:validateKeys(context, requiredKeys)
	for _, key in ipairs(requiredKeys) do
		assert(context[key], "Context." .. key .. " is nil")
	end
end

local function dragging(library, ui, uiForResizing, callback)
	local draggingActive, dragStartPosition, currentUIPosition, currentUISizeForUIResizing
	local eventNameToEnableDrag = "InputBegan"

	local function update(input)
		local pos = typeof(dragStartPosition) == "Vector2" and Vector2.new(input.Position.X, input.Position.Y) or input.Position
		callback(pos - dragStartPosition, ui, currentUIPosition, currentUISizeForUIResizing)
	end

	local function setInitialPositionsAndSize(initialDragStartPosition)
		draggingActive, library.dragging, dragStartPosition, currentUIPosition = true, true, initialDragStartPosition, ui.Position
		if uiForResizing then
			currentUISizeForUIResizing = uiForResizing.Size
		end
	end

	local enableDrag = function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			setInitialPositionsAndSize(input.Position)
		end
	end

	if ui.ClassName == "TextButton" then
		eventNameToEnableDrag, enableDrag = "MouseButton1Down", function()
			setInitialPositionsAndSize(UserInputService:GetMouseLocation())
		end
	end

	table.insert(library.Connections, ui[eventNameToEnableDrag]:Connect(enableDrag))
	table.insert(library.Connections, UserInputService.TouchMoved:Connect(function(input)
		if draggingActive then
			update(input)
		end
	end))
	table.insert(library.Connections, UserInputService.InputChanged:Connect(function(input)
		if draggingActive and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			update(input)
		end
	end))
	table.insert(library.Connections, UserInputService.InputEnded:Connect(function(input)
		if draggingActive and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
			draggingActive, library.dragging = false, false
		end
	end))
end

function Utility:draggable(library, uiToEnableDrag)
	dragging(library, uiToEnableDrag, nil, function(delta, ui, currentUIPosition)
		self:tween(ui, {
			Position = UDim2.new(currentUIPosition.X.Scale, currentUIPosition.X.Offset + delta.X, currentUIPosition.Y.Scale, currentUIPosition.Y.Offset + delta.Y),
		}, 0.15):Play()
	end)
end

function Utility:resizable(library, uiToEnableDrag, uiToResize)
	dragging(library, uiToEnableDrag, uiToResize, function(delta, _, _, currentUISizeForUIResizing)
		self:tween(uiToResize, {
			Size = UDim2.fromOffset(math.max(320, currentUISizeForUIResizing.X.Offset + delta.X), math.max(240, currentUISizeForUIResizing.Y.Offset + delta.Y)),
		}, 0.15):Play()
	end)
end

return Utility
]],

	["Theme.lua"] = [[
local Theme = {
	PrimaryBackgroundColor = Color3.fromRGB(18, 19, 25),
	SecondaryBackgroundColor = Color3.fromRGB(11, 12, 16),
	TertiaryBackgroundColor = Color3.fromRGB(255, 255, 255),
	TabBackgroundColor = Color3.fromRGB(36, 16, 22),
	PrimaryTextColor = Color3.fromRGB(246, 247, 252),
	SecondaryTextColor = Color3.fromRGB(158, 163, 178),
	PrimaryColor = Color3.fromRGB(228, 28, 46),
	ScrollingBarImageColor = Color3.fromRGB(228, 28, 46),
	Line = Color3.fromRGB(42, 44, 56),
}

local ThemeObjects = {}
for themeIndexName in pairs(Theme) do
	ThemeObjects[themeIndexName] = {}
end

function Theme:registerToObjects(objects, elementType)
	for _, data in ipairs(objects) do
		if data.object and (data.object.Name == "Frame" or data.object.Name == "Line" or data.object.Name == "CurrentTabLabel" or data.object.Name == "SubTabs") then
			for _, theme in pairs(data.theme) do
				if Theme[theme] ~= nil then
					pcall(function()
						data.object[data.property] = Theme[theme]
					end)
				end
			end
		end
	end

	for _, data in ipairs(objects) do
		if data.object then
			for _, theme in pairs(data.theme) do
				if ThemeObjects[theme] then
					if data.circleOn then
						table.insert(ThemeObjects[theme], { object = data.object, property = data.property, circleOn = data.circleOn })
					else
						table.insert(ThemeObjects[theme], { object = data.object, property = data.property })
						if theme ~= "PrimaryColor" and (elementType ~= "Tab" or elementType ~= "SubTab") then
							pcall(function()
								data.object[data.property] = Theme[theme]
							end)
						end
					end
				end
			end
		end
	end
end

function Theme:setTheme(themeName, color)
	if not ThemeObjects[themeName] then return end
	local tolerance = 0.01
	local function getDifference(c1, c2)
		return math.abs(c1.R - c2.R) + math.abs(c1.G - c2.G) + math.abs(c1.B - c2.B)
	end

	if (themeName == "SecondaryTextColor" and getDifference(color, Theme.PrimaryColor) <= tolerance)
		or (themeName == "PrimaryColor" and getDifference(color, Theme.SecondaryTextColor) <= tolerance)
		or (themeName == "SecondaryBackgroundColor" and getDifference(color, Theme.PrimaryBackgroundColor) <= tolerance)
		or (themeName == "PrimaryBackgroundColor" and getDifference(color, Theme.SecondaryBackgroundColor) <= tolerance) then
		return
	end

	for _, data in ipairs(ThemeObjects[themeName]) do
		if data.object and data.object.Parent then
			pcall(function()
				if getDifference(data.object[data.property], Theme[themeName]) <= tolerance then
					if not data.circleOn then
						data.object[data.property] = color
					end
					if themeName == "TertiaryBackgroundColor" and data.circleOn then
						data.object[data.property] = color
					end
				end
			end)
		end
	end

	Theme[themeName] = color
end

return Theme
]],

	["Popup.lua"] = [[
local Popup = {}
Popup.__index = Popup

local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local function tween(obj, props, dur)
	return TweenService:Create(obj, TweenInfo.new(dur or 0.2, Enum.EasingStyle.Circular, Enum.EasingDirection.Out), props)
end

local function getTransparentObjects(objects)
	local out = {}
	for _, object in ipairs(objects:GetDescendants()) do
		if object.Name ~= "CurrentValueLabel" and object.Name ~= "Checkmark" then
			if pcall(function() return object.BackgroundTransparency end) and object.BackgroundTransparency <= 0.1 then
				table.insert(out, { object = object, property = "BackgroundTransparency" })
			end
			if pcall(function() return object.TextTransparency end) and object.TextTransparency <= 0.1 then
				table.insert(out, { object = object, property = "TextTransparency" })
			end
			if pcall(function() return object.ImageTransparency end) and object.ImageTransparency <= 0.1 then
				table.insert(out, { object = object, property = "ImageTransparency" })
			end
		end
	end
	return out
end

function Popup.new(context)
	local self = setmetatable(context, Popup)

	local function resizePopup()
		if self.Popup and self.Popup:FindFirstChild("Inner") and self.Popup.Inner:FindFirstChild("UIListLayout") then
			local w = self.ScrollingFrame.Right.Visible
				and ((self.ScrollingFrame.AbsoluteSize.X - 7) * 0.5)
				or ((self.ScrollingFrame.AbsoluteSize.X - 7) * 0.75)
			local h = self.Popup.Inner.UIListLayout.AbsoluteContentSize.Y + (self.SizePadding or 14)
			self.Popup.Size = UDim2.fromOffset(math.max(120, w), math.max(40, h))
		end
	end

	if self.ScrollingFrame then
		table.insert(self.Library.Connections, self.ScrollingFrame:GetPropertyChangedSignal("AbsoluteSize"):Connect(resizePopup))
	end
	if self.Popup and self.Popup:FindFirstChild("Inner") and self.Popup.Inner:FindFirstChild("UIListLayout") then
		table.insert(self.Library.Connections, self.Popup.Inner.UIListLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(resizePopup))
	end
	if self.Target then
		table.insert(self.Library.Connections, self.Target:GetPropertyChangedSignal("AbsolutePosition"):Connect(function()
			if self.Popup and self.Target then
				self.Popup.Position = UDim2.fromOffset(self.Target.AbsolutePosition.X, self.Target.AbsolutePosition.Y + (self.PositionPadding or 25))
			end
		end))
	end

	return self
end

function Popup:hidePopupOnClickingOutside()
	local function checkOutside(input, gameProcessedEvent)
		if gameProcessedEvent then return end
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			if not self.Popup or not self.Popup.Visible then return end
			local addDropdownPadding = 0
			for _, v in pairs(self.Popup:GetDescendants()) do
				if v.Name == "List" and v.Size.Y.Offset > 0 then
					addDropdownPadding = v.Size.Y.Offset
				end
			end
			local widthPercent = (input.Position.X - self.Popup.AbsolutePosition.X) / math.max(1, self.Popup.AbsoluteSize.X)
			local lengthPercent = (input.Position.Y - self.Popup.AbsolutePosition.Y) / math.max(1, self.Popup.AbsoluteSize.Y + addDropdownPadding)
			if widthPercent < 0 or widthPercent > 1 or lengthPercent < 0 or lengthPercent > 1 then
				if not self.Library.dragging and not self.Library.sliderDragging and self.Popup.BackgroundTransparency <= 0.1 then
					self:showPopup(false, 1, 0.2)
				end
			end
		end
	end

	table.insert(self.Library.Connections, UserInputService.InputEnded:Connect(checkOutside))
	table.insert(self.Library.Connections, UserInputService.TouchEnded:Connect(checkOutside))
end

function Popup:togglePopup()
	return function()
		if not self.Popup then return end
		if self.Popup.BackgroundTransparency >= 0.9 or not self.Popup.Visible then
			if not self.isPicker then
				self:hidePopups(true)
			end
			self:showPopup(true, 0, 0)
		else
			self:showPopup(false, 1, 0.2)
		end
	end
end

function Popup:updateTransparentObjects(newTransparentObjects)
	self.TransparentObjects = getTransparentObjects(newTransparentObjects)
end

function Popup:hidePopups(objectCheck, popups)
	popups = self.Popups or popups
	if not popups then return end
	for _, data in pairs(getTransparentObjects(popups)) do
		if (not objectCheck) or (objectCheck and data.object ~= self.Popup) then
			tween(data.object, { [data.property] = 1 }, 0.2):Play()
		end
	end
	for _, popup in pairs(popups:GetChildren()) do
		if (not objectCheck) or (objectCheck and popup ~= self.Popup) then
			task.delay(0.2, function()
				if popup and popup.Parent then
					popup.Visible = false
				end
			end)
		end
	end
end

function Popup:showPopup(boolean, transparency, delayTime)
	if not self.Popup then return end
	for _, data in ipairs(self.TransparentObjects or {}) do
		if data.object and data.object.Parent then
			tween(data.object, { [data.property] = transparency }, 0.2):Play()
		end
	end
	if self.Inner then
		tween(self.Inner, { BackgroundTransparency = transparency }, 0.2):Play()
	end
	tween(self.Popup, { BackgroundTransparency = transparency }, 0.2):Play()
	task.delay(delayTime or 0, function()
		if self.Popup and self.Popup.Parent then
			self.Popup.Visible = boolean
		end
	end)
end

return Popup
]],

	["Navigation.lua"] = [[
local Navigation = {}
Navigation.__index = Navigation

function Navigation.new(context)
	local self = setmetatable(context, Navigation)
	assert(self.ScrollingFrame and self.Pages and self.Page, "Navigation missing required context keys")
	return self
end

function Navigation:enableFirstTab()
	if self.tweenTabOn then self.tweenTabOn() end
	self.Page.Visible = true
end

function Navigation:selectTab()
	local function showPage()
		for _, page in ipairs(self.Pages:GetChildren()) do
			if string.match(page.Name, "Page") and page.Visible then
				page.Visible = false
			end
		end
		self.Page.Visible = true
		if self.animation then self.animation() end
	end

	local function tweenTabs()
		for _, tab in ipairs(self.ScrollingFrame:GetChildren()) do
			if string.match(tab.Name, "Tab") and self.tweenTabsOff then
				self.tweenTabsOff(tab)
			end
		end
		if self.tweenTabOn then self.tweenTabOn() end
	end

	return function()
		if self.Page.Visible then return end
		showPage()
		tweenTabs()
	end
end

function Navigation:hoverEffect(boolean)
	return function()
		if self.Page.Visible then return end
		if boolean then
			if self.hoverOn then self.hoverOn() end
		else
			if self.hoverOff then self.hoverOff() end
		end
	end
end

return Navigation
]],

	["Toggle.lua"] = [[
local Toggle = {}
Toggle.__index = Toggle

function Toggle.new(context)
	local self = setmetatable(context, Toggle)
	self.state = self.state or false
	return self
end

function Toggle:switch()
	return function()
		self.state = not self.state
		if self.state then
			if self.switchOn then self.switchOn() end
		else
			if self.switchOff then self.switchOff() end
		end
		if self.callback then self.callback(self.state) end
	end
end

function Toggle:updateState(options)
	options = options or {}
	self.state = not not options.state
	if self.state then
		if self.switchOn then self.switchOn() end
	else
		if self.switchOff then self.switchOff() end
	end
	if self.callback then self.callback(self.state) end
end

return Toggle
]],

	["Slider.lua"] = [[
local Slider = {}
Slider.__index = Slider

local UserInputService = game:GetService("UserInputService")

function Slider.new(context)
	local self = setmetatable(context, Slider)
	self.dragging = false
	if self.autoSizeTextBox then self.autoSizeTextBox() end
	if self.TextBox then
		self.TextBox:GetPropertyChangedSignal("Text"):Connect(function()
			if self.autoSizeTextBox then self.autoSizeTextBox() end
		end)
		self.TextBox.FocusLost:Connect(function()
			local num = tonumber(self.TextBox.Text)
			if num then
				self:updateValue({ value = num })
			end
		end)
	end
	return self
end

function Slider:handleSlider()
	local function round(number)
		if not self.step or self.step == 0 then
			return math.floor(number)
		end
		local mult = 10 ^ self.step
		return math.round(number * mult) / mult
	end

	local function updateFromX(posX)
		local min, max = self.min, self.max
		local percent = math.clamp((posX - self.Line.AbsolutePosition.X) / math.max(1, self.Line.AbsoluteSize.X), 0, 1)
		local value = round((percent * (max - min)) + min)
		if self.showInfo then self.showInfo() end
		self:updateValue({ value = value })
	end

	self.Line.TextButton.MouseButton1Down:Connect(function(input)
		self.dragging = true
		if self.Library then self.Library.sliderDragging = true end
		updateFromX(input.Position.X)

		local touchMoved = UserInputService.TouchMoved:Connect(function(tInput)
			if self.dragging then updateFromX(tInput.Position.X) end
		end)
		local inputChanged = UserInputService.InputChanged:Connect(function(mInput)
			if self.dragging and mInput.UserInputType == Enum.UserInputType.MouseMovement then
				updateFromX(mInput.Position.X)
			end
		end)
		local touchEnded
		touchEnded = UserInputService.TouchEnded:Connect(function()
			self.dragging = false
			if self.Library then self.Library.sliderDragging = false end
			if self.dontShowInfo then self.dontShowInfo() end
			touchMoved:Disconnect()
			touchEnded:Disconnect()
		end)
		local inputEnded
		inputEnded = UserInputService.InputEnded:Connect(function(eInput)
			if eInput.UserInputType == Enum.UserInputType.MouseButton1 then
				self.dragging = false
				if self.Library then self.Library.sliderDragging = false end
				if self.dontShowInfo then self.dontShowInfo() end
				inputChanged:Disconnect()
				inputEnded:Disconnect()
			end
		end)

		if self.Connections then
			table.insert(self.Connections, touchMoved)
			table.insert(self.Connections, touchEnded)
			table.insert(self.Connections, inputChanged)
			table.insert(self.Connections, inputEnded)
		end
	end)

	self:updateValue({ value = self.value })
end

function Slider:updateValue(options)
	options = options or {}
	local newValue = options.value
	if typeof(newValue) ~= "number" then newValue = self.min end
	if newValue > self.max or newValue < self.min then
		newValue = math.clamp(newValue, self.min, self.max)
	end
	local span = math.max(1e-6, self.max - self.min)
	local percent = (newValue - self.min) / span
	if self.updateFill then self.updateFill(percent) end
	self.value = newValue
	if self.callback then self.callback(newValue) end
	if self.CurrentValueLabel then self.CurrentValueLabel.Text = tostring(newValue) end
	if self.TextBox then self.TextBox.Text = tostring(newValue) end
end

return Slider
]],

	["TextBox.lua"] = [[
local TextBox = {}
TextBox.__index = TextBox

function TextBox.new(context)
	return setmetatable(context, TextBox)
end

function TextBox:handleTextBox()
	if self.autoSizeTextBox then self.autoSizeTextBox() end
	self.TextBox:GetPropertyChangedSignal("Text"):Connect(function()
		if self.autoSizeTextBox then self.autoSizeTextBox() end
	end)
	self.TextBox.FocusLost:Connect(function(enterPressed)
		if self.callback then
			self.callback(self.TextBox.Text, enterPressed)
		end
	end)
end

return TextBox
]],

	["Keybind.lua"] = [[
local Keybind = {}
Keybind.__index = Keybind

local UserInputService = game:GetService("UserInputService")

function Keybind.new(context)
	local self = setmetatable(context, Keybind)
	self.onHeldDebounce = false
	if self.autoSizeBackground then self.autoSizeBackground() end
	if self.TextButton then
		self.TextButton:GetPropertyChangedSignal("Text"):Connect(function()
			if self.autoSizeBackground then self.autoSizeBackground() end
		end)
	end
	return self
end

function Keybind:handleKeybind()
	local changingBind = false
	self.TextButton.MouseButton1Down:Connect(function()
		changingBind = true
		if self.Library then self.Library.processedEvent = true end
		if self.Exclusions then
			for i, keyCode in ipairs(self.Exclusions) do
				if self.TextButton.Text == keyCode then
					table.remove(self.Exclusions, i)
				end
			end
		end
		self.TextButton.Text = "Changing..."
	end)

	local inputBegan = UserInputService.InputBegan:Connect(function(input, gameProcessedEvent)
		if gameProcessedEvent or input.UserInputType ~= Enum.UserInputType.Keyboard then return end
		if changingBind then
			if not self.Exclusions or not table.find(self.Exclusions, input.KeyCode.Name) then
				self.TextButton.Text = input.KeyCode.Name
				if self.Exclusions then table.insert(self.Exclusions, input.KeyCode.Name) end
				changingBind = false
				if self.Library then self.Library.processedEvent = false end
			end
			return
		end
		if input.KeyCode.Name == self.TextButton.Text and not (self.Library and self.Library.processedEvent) then
			if self.onHeld then
				self.onHeldDebounce = true
				while self.onHeldDebounce do
					if self.callback then self.callback(input.KeyCode.Name) end
					task.wait()
				end
			else
				if self.callback then self.callback(input.KeyCode.Name) end
			end
		end
	end)

	local inputEnded = UserInputService.InputEnded:Connect(function(input, gameProcessedEvent)
		if not gameProcessedEvent and input.UserInputType == Enum.UserInputType.Keyboard and self.onHeld and input.KeyCode.Name == self.TextButton.Text then
			self.onHeldDebounce = false
		end
	end)

	if self.Connections then
		table.insert(self.Connections, inputBegan)
		table.insert(self.Connections, inputEnded)
	end
end

function Keybind:updateKeybind(options)
	options = options or {}
	local bind = options.bind or "None"
	self.onHeld = options.onHeld or false
	if not self.Exclusions or not table.find(self.Exclusions, bind) then
		self.TextButton.Text = bind
		if self.Exclusions and bind ~= "None" then
			table.insert(self.Exclusions, bind)
		end
	else
		self.TextButton.Text = "None"
	end
end

return Keybind
]],

	["Dropdown.lua"] = [[
local Dropdown = {}
Dropdown.__index = Dropdown

function Dropdown.new(context)
	local self = setmetatable(context, Dropdown)
	self.value = self.default
	self.multipleTable = {}
	return self
end

function Dropdown:handleDropdown()
	local function updateValue(newValue)
		self.value = newValue
		if self.callback then self.callback(self.value) end
		self.TextButton.Text = (typeof(newValue) == "table" and self.multiple)
			and (#self.multipleTable > 0 and table.concat(newValue, ", ") or "None")
			or tostring(newValue)
	end

	local function setDefault(dropButton, value)
		if type(self.default) == "table" and table.find(self.default, value) then
			if self.tweenDropButtonOn then self.tweenDropButtonOn(dropButton) end
			if not self.multiple then
				updateValue(value)
			else
				table.insert(self.multipleTable, value)
				updateValue(self.multipleTable)
			end
		elseif not self.multiple and self.default == value then
			if self.tweenDropButtonOn then self.tweenDropButtonOn(dropButton) end
			updateValue(value)
		end
	end

	local function choose(dropButton, value)
		return function()
			if not self.multiple then
				for _, button in ipairs(self.DropButtons:GetChildren()) do
					if button.Name == "DropButton" and button:FindFirstChild("TextButton") and self.tweenDropButtonOff then
						self.tweenDropButtonOff(button.TextButton)
					end
				end
				if self.tweenDropButtonOn then self.tweenDropButtonOn(dropButton) end
				updateValue(value)
			else
				local idx = table.find(self.multipleTable, value)
				if not idx then
					if self.tweenDropButtonOn then self.tweenDropButtonOn(dropButton) end
					table.insert(self.multipleTable, value)
				else
					if self.tweenDropButtonOff then self.tweenDropButtonOff(dropButton) end
					table.remove(self.multipleTable, idx)
				end
				updateValue(self.multipleTable)
			end
		end
	end

	for _, value in ipairs(self.list or {}) do
		local dropButton = self.createDropButton(value)
		setDefault(dropButton, value)
		dropButton.MouseButton1Down:Connect(choose(dropButton, value))
	end
end

function Dropdown:updateList(options)
	options = options or {}
	for _, button in ipairs(self.DropButtons:GetChildren()) do
		if button.Name == "DropButton" then
			button:Destroy()
		end
	end
	self.list = options.list or {}
	self.default = options.default or {}
	self.multipleTable = {}
	self:handleDropdown()
end

function Dropdown:getValue()
	return self.value
end

return Dropdown
]],

	["ColorPicker.lua"] = [[
local ColorPicker = {}
ColorPicker.__index = ColorPicker

local UserInputService = game:GetService("UserInputService")

function ColorPicker.new(context)
	local self = setmetatable(context, ColorPicker)
	self.sliderDragging = false
	self.hsvDragging = false
	self.H = 0
	self.S = 1
	self.V = 1
	return self
end

function ColorPicker:updateAssetsColors()
	local col = Color3.fromHSV(self.H, self.S, self.V)
	if self.HSV then self.HSV.BackgroundColor3 = Color3.fromHSV(self.H, 1, 1) end
	if self.Submit and self.Submit:FindFirstChild("Background") then
		self.Submit.Background.BackgroundColor3 = col
	end
	if self.Hex then self.Hex.Text = col:ToHex() end
	if self.RGB then
		self.RGB.Text = string.format("%d, %d, %d", math.floor(col.R * 255 + 0.5), math.floor(col.G * 255 + 0.5), math.floor(col.B * 255 + 0.5))
	end
end

function ColorPicker:updateDragPositions()
	if self.Slider and self.Slider:FindFirstChild("Drag") then
		self.Slider.Drag.Position = UDim2.new(self.H, 0, 0.5, 0)
	end
	if self.HSV and self.HSV:FindFirstChild("Drag") then
		self.HSV.Drag.Position = UDim2.new(self.S, 0, 1 - self.V, 0)
	end
end

function ColorPicker:handleColorPicker()
	self:updateColor({ color = self.color or Color3.fromRGB(228, 28, 46) })

	local function updateHue(posX)
		local pct = math.clamp((posX - self.Slider.AbsolutePosition.X) / math.max(1, self.Slider.AbsoluteSize.X), 0, 1)
		self.H = pct
		if self.Slider:FindFirstChild("Drag") then
			self.Slider.Drag.Position = UDim2.new(pct, 0, 0.5, 0)
		end
		self:updateAssetsColors()
	end

	local function updateSV(posX, posY)
		local pctX = math.clamp((posX - self.HSV.AbsolutePosition.X) / math.max(1, self.HSV.AbsoluteSize.X), 0, 1)
		local pctY = math.clamp((posY - self.HSV.AbsolutePosition.Y) / math.max(1, self.HSV.AbsoluteSize.Y), 0, 1)
		self.S = pctX
		self.V = 1 - pctY
		self:updateAssetsColors()
		self:updateDragPositions()
	end

	if self.Slider and self.Slider:FindFirstChild("TextButton") then
		self.Slider.TextButton.MouseButton1Down:Connect(function(input)
			self.sliderDragging = true
			updateHue(input.Position.X)
		end)
	end

	if self.HSV and self.HSV:FindFirstChild("TextButton") then
		self.HSV.TextButton.MouseButton1Down:Connect(function(input)
			self.hsvDragging = true
			updateSV(input.Position.X, input.Position.Y)
		end)
	end

	local inputChanged = UserInputService.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			if self.sliderDragging then
				updateHue(input.Position.X)
			elseif self.hsvDragging then
				updateSV(input.Position.X, input.Position.Y)
			end
		end
	end)

	local inputEnded = UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			self.sliderDragging = false
			self.hsvDragging = false
		end
	end)

	if self.Connections then
		table.insert(self.Connections, inputChanged)
		table.insert(self.Connections, inputEnded)
	end

	if self.Hex then
		self.Hex.FocusLost:Connect(function()
			local clean = self.Hex.Text:gsub("^#", "")
			if string.match(clean, "^%x%x%x%x%x%x$") then
				self.H, self.S, self.V = Color3.fromHex(clean):ToHSV()
			end
			self:updateAssetsColors()
			self:updateDragPositions()
		end)
	end

	if self.RGB then
		self.RGB.FocusLost:Connect(function()
			local r, g, b = string.match(self.RGB.Text, "^%s*(%d+)%s*,%s*(%d+)%s*,%s*(%d+)%s*$")
			if r and g and b then
				r, g, b = math.clamp(tonumber(r), 0, 255), math.clamp(tonumber(g), 0, 255), math.clamp(tonumber(b), 0, 255)
				self.H, self.S, self.V = Color3.fromRGB(r, g, b):ToHSV()
			end
			self:updateAssetsColors()
			self:updateDragPositions()
		end)
	end

	if self.Submit and self.Submit:FindFirstChild("TextLabel") and self.Submit.TextLabel:FindFirstChild("TextButton") then
		self.Submit.TextLabel.TextButton.MouseButton1Down:Connect(function()
			local finalCol = Color3.fromHSV(self.H, self.S, self.V)
			self.color = finalCol
			if self.Background then self.Background.BackgroundColor3 = finalCol end
			if self.submitAnimation then self.submitAnimation() end
			if self.callback then self.callback(finalCol) end
		end)
		if self.hoveringOn then self.Submit.TextLabel.MouseEnter:Connect(self.hoveringOn) end
		if self.hoveringOff then self.Submit.TextLabel.MouseLeave:Connect(self.hoveringOff) end
	end
end

function ColorPicker:updateColor(options)
	options = options or {}
	local col = options.color or Color3.fromRGB(228, 28, 46)
	self.color = col
	self.H, self.S, self.V = col:ToHSV()
	self:updateAssetsColors()
	self:updateDragPositions()
	if self.Background then self.Background.BackgroundColor3 = col end
	if self.callback then self.callback(col) end
end

return ColorPicker
]],
}

if typeof(writefile) == "function" then
	for fileName, content in next, scriptData do
		pcall(function()
			writefile("CachedElements/" .. fileName, content)
		end)
	end
end

local function getFileName(url)
	return url:match(".+/([^/]+)$") or url
end

local function loadModule(moduleUrl)
	local fileName = getFileName(moduleUrl)
	local localPath = "CachedElements/" .. fileName

	if scriptData[fileName] then
		local fn = loadstring(scriptData[fileName])
		if fn then
			local ok, mod = pcall(fn)
			if ok and mod ~= nil then
				return mod
			end
		end
	end

	if typeof(isfile) == "function" and typeof(readfile) == "function" and isfile(localPath) then
		local raw = readfile(localPath)
		local fn = loadstring(raw)
		if fn then
			local ok, mod = pcall(fn)
			if ok and mod ~= nil then
				return mod
			end
		end
	end

	if typeof(request) == "function" then
		local res = request({ Url = moduleUrl, Method = "GET" })
		if res and res.Body and not res.Body:match("^%s*404:") then
			if typeof(writefile) == "function" then
				pcall(writefile, localPath, res.Body)
			end
			local fn = loadstring(res.Body)
			if fn then
				local ok, mod = pcall(fn)
				if ok and mod ~= nil then
					return mod
				end
			end
		end
	end

	error("KeliBuild UI: failed to load module " .. tostring(moduleUrl))
end

local Assets = ScreenGui.Assets
local Modules = {
	Dropdown = loadModule("Dropdown.lua"),
	Toggle = loadModule("Toggle.lua"),
	Popup = loadModule("Popup.lua"),
	Slider = loadModule("Slider.lua"),
	Keybind = loadModule("Keybind.lua"),
	TextBox = loadModule("TextBox.lua"),
	Navigation = loadModule("Navigation.lua"),
	ColorPicker = loadModule("ColorPicker.lua"),
}

local Utility = loadModule("Utility.lua")
local Theme = loadModule("Theme.lua")
Library.Theme = Theme

local Popups = ScreenGui.Popups

ScreenGui.Name = "KeliBuild"
local Glow = ScreenGui.Glow
Glow.Size = UDim2.fromOffset(Library.sizeX, Library.sizeY)

local Background = Glow.Background
local Tabs = Background.Tabs
local Filler = Tabs.Filler
local Resize = Filler.Resize
local Line = Filler.Line
local Title = Tabs.Frame.Title

local tabResizing = false
Resize.MouseButton1Down:Connect(function()
	tabResizing = true
end)

local function applyTabResize(inputX)
	local newSizeX = math.clamp(inputX - Glow.AbsolutePosition.X, 72, 208)
	Utility:tween(Tabs, { Size = UDim2.new(0, newSizeX, 1, 0) }, 0.15):Play()
	Utility:tween(Background.Pages, { Size = UDim2.new(1, -newSizeX, 1, 0) }, 0.15):Play()
end

local touchMoved = UserInputService.TouchMoved:Connect(function(input)
	if tabResizing and input then
		applyTabResize(input.Position.X)
	end
end)

local inputChanged = UserInputService.InputChanged:Connect(function(input)
	if tabResizing and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
		applyTabResize(input.Position.X)
	end
end)

local touchEnded = UserInputService.TouchEnded:Connect(function()
	if tabResizing then
		tabResizing = false
	end
end)

table.insert(Connections, touchMoved)
table.insert(Connections, inputChanged)
table.insert(Connections, touchEnded)

Resize.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		tabResizing = false
	end
end)

Glow:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
	local isNarrow = Glow.AbsoluteSize.X <= 660
	for _, data in ipairs(Library.SectionFolder.Right) do
		if isNarrow then
			data.folders.Right.Visible = false
			data.folders.Left.Size = UDim2.fromScale(1, 1)
			data.object.Parent = data.folders.Left
		else
			data.folders.Left.Size = UDim2.new(0.5, -7, 1, 0)
			data.folders.Right.Visible = true
			data.object.Parent = data.folders.Right
		end
	end

	for _, data in ipairs(Library.SectionFolder.Left) do
		if isNarrow then
			data.folders.Right.Visible = false
			data.folders.Left.Size = UDim2.fromScale(1, 1)
		else
			data.folders.Left.Size = UDim2.new(0.5, -7, 1, 0)
			data.folders.Right.Visible = true
		end
	end
end)

function Library.new(options)
	options = options or {}
	Utility:validateOptions(options, {
		sizeX = { Default = Library.sizeX, ExpectedType = "number" },
		sizeY = { Default = Library.sizeY, ExpectedType = "number" },
		tabSizeX = { Default = Library.tabSizeX, ExpectedType = "number" },
		title = { Default = "KeliBuild", ExpectedType = "string" },
		PrimaryBackgroundColor = { Default = Library.Theme.PrimaryBackgroundColor, ExpectedType = "Color3" },
		SecondaryBackgroundColor = { Default = Library.Theme.SecondaryBackgroundColor, ExpectedType = "Color3" },
		TertiaryBackgroundColor = { Default = Library.Theme.TertiaryBackgroundColor, ExpectedType = "Color3" },
		TabBackgroundColor = { Default = Library.Theme.TabBackgroundColor, ExpectedType = "Color3" },
		PrimaryTextColor = { Default = Library.Theme.PrimaryTextColor, ExpectedType = "Color3" },
		SecondaryTextColor = { Default = Library.Theme.SecondaryTextColor, ExpectedType = "Color3" },
		PrimaryColor = { Default = Library.Theme.PrimaryColor, ExpectedType = "Color3" },
		ScrollingBarImageColor = { Default = Library.Theme.ScrollingBarImageColor, ExpectedType = "Color3" },
		Line = { Default = Library.Theme.Line, ExpectedType = "Color3" },
	})

	Library.tabSizeX = math.clamp(options.tabSizeX, 72, 208)
	Library.sizeX = options.sizeX
	Library.sizeY = options.sizeY
	Library.Theme.PrimaryBackgroundColor = options.PrimaryBackgroundColor
	Library.Theme.SecondaryBackgroundColor = options.SecondaryBackgroundColor
	Library.Theme.TertiaryBackgroundColor = options.TertiaryBackgroundColor
	Library.Theme.TabBackgroundColor = options.TabBackgroundColor
	Library.Theme.PrimaryTextColor = options.PrimaryTextColor
	Library.Theme.SecondaryTextColor = options.SecondaryTextColor
	Library.Theme.PrimaryColor = options.PrimaryColor
	Library.Theme.ScrollingBarImageColor = options.ScrollingBarImageColor
	Library.Theme.Line = options.Line

	ScreenGui.Enabled = true
	Title.Text = options.title
	Glow.Size = UDim2.fromOffset(options.sizeX, options.sizeY)
end

function Library:createAddons(text, imageButton, scrollingFrame, additionalAddons)
	local Addon = Assets.Elements.Addons:Clone()
	Addon.Size = UDim2.fromOffset(scrollingFrame.AbsoluteSize.X * 0.5, Addon.Inner.UIListLayout.AbsoluteContentSize.Y)
	table.insert(self.Addons, Addon)

	local Inner = Addon.Inner
	local TextLabel = Inner.TextLabel
	TextLabel.Text = text .. " Addons"

	local PopupContext = Utility:validateContext({
		Popup = { Value = Addon, ExpectedType = "Instance" },
		Target = { Value = imageButton, ExpectedType = "Instance" },
		Library = { Value = Library, ExpectedType = "table" },
		TransparentObjects = { Value = Utility:getTransparentObjects(Addon), ExpectedType = "table" },
		ScrollingFrame = { Value = scrollingFrame, ExpectedType = "Instance" },
		Popups = { Value = Popups, ExpectedType = "Instance" },
		Inner = { Value = Inner, ExpectedType = "Instance" },
		PositionPadding = { Value = 25, ExpectedType = "number" },
		SizePadding = { Value = 30, ExpectedType = "number" },
	})

	Theme:registerToObjects({
		{ object = Addon, property = "BackgroundColor3", theme = { "Line" } },
		{ object = Inner, property = "BackgroundColor3", theme = { "PrimaryBackgroundColor" } },
		{ object = TextLabel, property = "TextColor3", theme = { "PrimaryTextColor" } },
	})

	local Popup = Modules.Popup.new(PopupContext)
	imageButton.MouseButton1Down:Connect(Popup:togglePopup())
	Popup:hidePopupOnClickingOutside()

	local DefaultAddons = {
		createToggle = function(_, opts) Library:createToggle(opts, Addon.Inner, scrollingFrame) end,
		createSlider = function(_, opts) Library:createSlider(opts, Addon.Inner, scrollingFrame) end,
		createDropdown = function(_, opts)
			opts = opts or {}
			opts.default = opts.default or {}
			Library:createDropdown(opts, Addon.Inner, scrollingFrame)
		end,
		createPicker = function(_, opts) Library:createPicker(opts, Addon.Inner, scrollingFrame, true) end,
		createKeybind = function(_, opts) Library:createKeybind(opts, Addon.Inner, scrollingFrame) end,
		createButton = function(_, opts) Library:createButton(opts, Addon.Inner, scrollingFrame) end,
		createTextBox = function(_, opts) Library:createTextBox(opts, Addon.Inner, scrollingFrame) end,
	}

	for key, value in pairs(additionalAddons or {}) do
		DefaultAddons[key] = value
	end

	return setmetatable({}, {
		__index = function(_, key)
			local originalFunction = DefaultAddons[key]
			if type(originalFunction) == "function" then
				return function(...)
					if string.match(key, "create") then
						if Addon.Parent == nil then
							Addon.Parent = Popups
						end
						imageButton.Visible = true
					end
					return originalFunction(...), Popup:updateTransparentObjects(Addon)
				end
			end
			return originalFunction
		end,
		__newindex = function(_, key, value)
			DefaultAddons[key] = value
		end,
	})
end

function Library:destroy()
	for _, rbxSignal in ipairs(Connections) do
		pcall(function()
			rbxSignal:Disconnect()
		end)
	end
	task.wait(0.1)
	pcall(function()
		ScreenGui:Destroy()
	end)
end

function Library:createLabel(options)
	options = options or {}
	Utility:validateOptions(options, {
		text = { Default = "KeliBuild", ExpectedType = "string" },
	})

	options.text = string.upper(options.text)
	local ScrollingFrame = Background.Tabs.Frame.ScrollingFrame

	local LineObj = Assets.Tabs.Line:Clone()
	LineObj.Visible = true
	LineObj.BackgroundColor3 = Theme.Line
	LineObj.Parent = ScrollingFrame

	local TextLabel = Assets.Tabs.TextLabel:Clone()
	TextLabel.Visible = true
	TextLabel.Text = options.text
	TextLabel.Parent = ScrollingFrame

	for _, child in ipairs(ScrollingFrame:GetChildren()) do
		if child.Name ~= "Line" then
			continue
		end
		self.lineIndex += 1
		if self.lineIndex == 1 then
			child:Destroy()
		end
	end

	Theme:registerToObjects({
		{ object = TextLabel, property = "TextColor3", theme = { "SecondaryTextColor" } },
		{ object = LineObj, property = "BackgroundColor3", theme = { "Line" } },
	})
end

function Library:createTab(options)
	options = options or {}
	Utility:validateOptions(options, {
		text = { Default = "Tab", ExpectedType = "string" },
		icon = { Default = "124718082122263", ExpectedType = "string" },
	})

	Background.Tabs.Size = UDim2.new(0, Library.tabSizeX, 1, 0)
	Background.Pages.Size = UDim2.new(1, -Library.tabSizeX, 1, 0)

	local ScrollingFrame = Background.Tabs.Frame.ScrollingFrame
	local Tab = Assets.Tabs.Tab:Clone()
	Tab.Visible = true
	Tab.Parent = ScrollingFrame

	local ImageButton = Tab.ImageButton
	local Icon = ImageButton.Icon
	Icon.Image = "rbxassetid://" .. options.icon

	local TextButton = ImageButton.TextButton
	TextButton.Text = options.text

	local Page = Assets.Pages.Page:Clone()
	Page.Parent = Background.Pages

	local Frame = Page.Frame
	local PageLine = Frame.Line
	local CurrentTabLabel = Frame.CurrentTabLabel
	CurrentTabLabel.Text = options.text
	CurrentTabLabel.TextColor3 = Theme.PrimaryTextColor

	local SubTabs = Page.SubTabs
	local SubLine = SubTabs.Line

	local function tweenTabAssets(tab, icon, textButton, color, backgroundColor3, backgroundTransparency, textTransparency, imageTransparency)
		Utility:tween(tab, { BackgroundColor3 = backgroundColor3, BackgroundTransparency = backgroundTransparency }, 0.35):Play()
		Utility:tween(icon, { ImageTransparency = imageTransparency, ImageColor3 = color }, 0.35):Play()
		Utility:tween(textButton, { TextColor3 = color, TextTransparency = textTransparency }, 0.35):Play()
	end

	local function fadeAnimation()
		local function tweenFadeAndPage(fade, backgroundTransparency, paddingY)
			Utility:tween(fade, { BackgroundTransparency = backgroundTransparency }, 0.2):Play()
			Utility:tween(CurrentTabLabel.UIPadding, { PaddingBottom = UDim.new(0, paddingY) }, 0.2):Play()
		end

		for _, subPage in ipairs(Page:GetChildren()) do
			if subPage.Name == "SubPage" and subPage.Visible and subPage:FindFirstChild("ScrollingFrame") then
				Utility:tween(subPage.ScrollingFrame.UIPadding, { PaddingTop = UDim.new(0, 10) }, 0.2):Play()
				task.delay(0.2, function()
					Utility:tween(subPage.ScrollingFrame.UIPadding, { PaddingTop = UDim.new(0, 0) }, 0.2):Play()
				end)
			end
		end

		local Fade = Assets.Pages.Fade:Clone()
		Fade.BackgroundTransparency = 1
		Fade.Visible = true
		Fade.Parent = Background.Pages

		tweenFadeAndPage(Fade, 0, 14)
		task.delay(0.2, function()
			tweenFadeAndPage(Fade, 1, 0)
			task.wait(0.2)
			Fade:Destroy()
		end)
	end

	local Context = Utility:validateContext({
		Page = { Value = Page, ExpectedType = "Instance" },
		Pages = { Value = Background.Pages, ExpectedType = "Instance" },
		Popups = { Value = Popups, ExpectedType = "Instance" },
		ScrollingFrame = { Value = ScrollingFrame, ExpectedType = "Instance" },
		animation = { Value = fadeAnimation, ExpectedType = "function" },
		tweenTabOn = { Value = function()
			tweenTabAssets(Tab, Icon, TextButton, Theme.PrimaryColor, Theme.TabBackgroundColor, 0, 0, 0)
		end, ExpectedType = "function" },
		tweenTabsOff = { Value = function(tab)
			tweenTabAssets(tab, tab.ImageButton.Icon, tab.ImageButton.TextButton, Theme.SecondaryTextColor, Theme.TabBackgroundColor, 1, 0, 0)
		end, ExpectedType = "function" },
		hoverOn = { Value = function()
			tweenTabAssets(Tab, Icon, TextButton, Theme.PrimaryColor, Theme.TabBackgroundColor, 0.16, 0.3, 0.3)
		end, ExpectedType = "function" },
		hoverOff = { Value = function()
			tweenTabAssets(Tab, Icon, TextButton, Theme.SecondaryTextColor, Theme.TabBackgroundColor, 1, 0, 0)
		end, ExpectedType = "function" },
	})

	local Navigation = Modules.Navigation.new(Context)
	if not self.firstTabDebounce then
		Navigation:enableFirstTab()
		self.firstTabDebounce = true
	end

	ScrollingFrame.UIListLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
		ScrollingFrame.CanvasSize = UDim2.new(0, 0, 0, ScrollingFrame.UIListLayout.AbsoluteContentSize.Y + ScrollingFrame.UIListLayout.Padding.Offset)
	end)

	ImageButton.MouseButton1Down:Connect(Navigation:selectTab())
	Icon.MouseButton1Down:Connect(Navigation:selectTab())
	TextButton.MouseButton1Down:Connect(Navigation:selectTab())
	ImageButton.MouseEnter:Connect(Navigation:hoverEffect(true))
	ImageButton.MouseLeave:Connect(Navigation:hoverEffect(false))

	Theme:registerToObjects({
		{ object = Tab, property = "BackgroundColor3", theme = { "TabBackgroundColor" } },
		{ object = Icon, property = "ImageColor3", theme = { "SecondaryTextColor", "PrimaryColor" } },
		{ object = TextButton, property = "TextColor3", theme = { "SecondaryTextColor", "PrimaryColor" } },
		{ object = Frame, property = "BackgroundColor3", theme = { "PrimaryBackgroundColor" } },
		{ object = SubTabs, property = "BackgroundColor3", theme = { "PrimaryBackgroundColor" } },
		{ object = PageLine, property = "BackgroundColor3", theme = { "Line" } },
		{ object = SubLine, property = "BackgroundColor3", theme = { "Line" } },
		{ object = CurrentTabLabel, property = "TextColor3", theme = { "PrimaryTextColor" } },
	}, "Tab")

	return setmetatable({ Page = Page }, Library)
end

function Library:createSubTab(options)
	options = options or {}
	Utility:validateOptions(options, {
		sectionStyle = { Default = "Double", ExpectedType = "string" },
		text = { Default = "SubTab", ExpectedType = "string" },
	})

	local Moveable = self.Page.SubTabs.Frame.Moveable
	local Underline, ScrollingFrame = Moveable.Underline, Moveable.Parent.ScrollingFrame

	local SubPage = Assets.Pages.SubPage:Clone()
	SubPage.Parent = self.Page

	local Left, Right = SubPage.ScrollingFrame.Left, SubPage.ScrollingFrame.Right

	local SubTab = Assets.Pages.SubTab:Clone()
	SubTab.Visible = true
	SubTab.Text = options.text
	SubTab.TextColor3 = Theme.SecondaryTextColor
	SubTab.Parent = ScrollingFrame

	SubTab.Size = UDim2.new(0, TextService:GetTextSize(options.text, 15, Enum.Font.MontserratMedium, SubTab.AbsoluteSize).X, 1, 0)

	local subTabIndex, subTabPosition = 0, 0
	for index, subTab in ipairs(ScrollingFrame:GetChildren()) do
		if subTab.Name ~= "SubTab" then
			continue
		end
		subTabIndex += 1
		if subTabIndex == 1 then
			subTabPosition = 0
		else
			local condition, object = Utility:lookBeforeChildOfObject(index, ScrollingFrame, "SubTab")
			subTabPosition += subTab.Size.X.Offset + ScrollingFrame.UIListLayout.Padding.Offset
			if condition and object then
				subTabPosition -= (subTab.Size.X.Offset - object.Size.X.Offset)
			end
		end
	end

	local function tweenSubTabAssets(subTab, underline, textColor, textTransparency, disableUnderlineTween)
		Utility:tween(subTab, { TextColor3 = textColor, TextTransparency = textTransparency }, 0.2):Play()
		if not disableUnderlineTween then
			Utility:tween(underline, {
				BackgroundColor3 = Theme.PrimaryColor,
				Position = UDim2.new(0, subTabPosition, 1, 0),
				Size = UDim2.new(0, subTab.Size.X.Offset, 0, 2),
			}, 0.2):Play()
		end
	end

	local function autoCanvasSizeSubPageScrollingFrame()
		local max = math.max(Left.UIListLayout.AbsoluteContentSize.Y, Right.UIListLayout.AbsoluteContentSize.Y)
		SubPage.ScrollingFrame.CanvasSize = UDim2.new(0, 0, 0, max)
	end

	local function updateSectionAnimation()
		Utility:tween(SubPage.ScrollingFrame.UIPadding, { PaddingTop = UDim.new(0, 10) }, 0.2):Play()
		task.delay(0.2, function()
			Utility:tween(SubPage.ScrollingFrame.UIPadding, { PaddingTop = UDim.new(0, 0) }, 0.2):Play()
		end)
	end

	local Context = Utility:validateContext({
		Page = { Value = SubPage, ExpectedType = "Instance" },
		Pages = { Value = self.Page, ExpectedType = "Instance" },
		Popups = { Value = Popups, ExpectedType = "Instance" },
		ScrollingFrame = { Value = ScrollingFrame, ExpectedType = "Instance" },
		animation = { Value = updateSectionAnimation, ExpectedType = "function" },
		tweenTabOn = { Value = function()
			tweenSubTabAssets(SubTab, Underline, Theme.PrimaryColor, 0, false)
		end, ExpectedType = "function" },
		tweenTabsOff = { Value = function(subTab)
			tweenSubTabAssets(subTab, Underline, Theme.SecondaryTextColor, 0, true)
		end, ExpectedType = "function" },
		hoverOn = { Value = function()
			tweenSubTabAssets(SubTab, Underline, Theme.PrimaryColor, 0.3, true)
		end, ExpectedType = "function" },
		hoverOff = { Value = function()
			tweenSubTabAssets(SubTab, Underline, Theme.SecondaryTextColor, 0, true)
		end, ExpectedType = "function" },
	})

	local Navigation = Modules.Navigation.new(Context)
	if not self.firstSubTabDebounce then
		Navigation:enableFirstTab()
		self.firstSubTabDebounce = true
	end

	Left.UIListLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(autoCanvasSizeSubPageScrollingFrame)
	Right.UIListLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(autoCanvasSizeSubPageScrollingFrame)

	SubTab.MouseButton1Down:Connect(Navigation:selectTab())
	SubTab.MouseEnter:Connect(Navigation:hoverEffect(true))
	SubTab.MouseLeave:Connect(Navigation:hoverEffect(false))

	Theme:registerToObjects({
		{ object = Underline, property = "BackgroundColor3", theme = { "PrimaryColor" } },
		{ object = SubTab, property = "TextColor3", theme = { "SecondaryTextColor", "PrimaryColor" } },
		{ object = SubPage.ScrollingFrame, property = "ScrollBarImageColor3", theme = { "ScrollingBarImageColor" } },
	}, "SubTab")

	return setmetatable({ Left = Left, Right = Right, sectionStyle = options.sectionStyle }, Library)
end

function Library:createSection(options)
	options = options or {}
	Utility:validateOptions(options, {
		text = { Default = "Section", ExpectedType = "string" },
		position = { Default = "Left", ExpectedType = "string" },
	})

	local Section = Assets.Pages.Section:Clone()
	Section.Visible = true
	Section.Parent = self[options.position]

	local cam = workspace.CurrentCamera
	local screenSize = cam and cam.ViewportSize or Vector2.new(1280, 720)
	if self.sectionStyle == "Single" or (screenSize.X <= 740 and screenSize.Y <= 590) or self.sizeX <= 660 then
		if options.position == "Right" then
			table.insert(self.SectionFolder.Right, { folders = { Left = self.Left, Right = self.Right }, object = Section })
		end
		self.Right.Visible = false
		self.Left.Size = UDim2.fromScale(1, 1)
		Section.Parent = self.Left
	end

	if options.position == "Right" and self.sectionStyle ~= "Single" then
		table.insert(self.SectionFolder.Right, { folders = { Left = self.Left, Right = self.Right }, object = Section })
	elseif options.position == "Left" and self.sectionStyle ~= "Single" then
		table.insert(self.SectionFolder.Left, { folders = { Left = self.Left, Right = self.Right }, object = Section })
	end

	local Inner = Section.Inner
	local TextLabel = Inner.TextLabel
	TextLabel.Text = options.text

	Section.Inner.UIListLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
		Section.Size = UDim2.new(1, 0, 0, Section.Inner.UIListLayout.AbsoluteContentSize.Y + 28)
	end)

	Theme:registerToObjects({
		{ object = Section, property = "BackgroundColor3", theme = { "Line" } },
		{ object = Inner, property = "BackgroundColor3", theme = { "PrimaryBackgroundColor" } },
		{ object = TextLabel, property = "TextColor3", theme = { "PrimaryTextColor" } },
	})

	return setmetatable({ Section = Inner, ScrollingFrame = Section.Parent.Parent }, Library)
end

function Library:createToggle(options, parent, scrollingFrame)
	options = options or {}
	Utility:validateOptions(options, {
		text = { Default = "Toggle", ExpectedType = "string" },
		state = { Default = false, ExpectedType = "boolean" },
		callback = { Default = function() end, ExpectedType = "function" },
	})

	scrollingFrame = self.ScrollingFrame or scrollingFrame
	local Toggle = Assets.Elements.Toggle:Clone()
	Toggle.Visible = true
	Toggle.Parent = parent or self.Section

	local TextLabel = Toggle.TextLabel
	TextLabel.Text = options.text

	local ImageButton = TextLabel.ImageButton
	local TextButton = TextLabel.TextButton
	local Background = TextButton.Background
	local Circle = Background.Circle

	local function tweenToggleAssets(backgroundColor, circleColor, anchorPoint, position)
		Utility:tween(Background, { BackgroundColor3 = backgroundColor }, 0.2):Play()
		Utility:tween(Circle, { BackgroundColor3 = circleColor, AnchorPoint = anchorPoint, Position = position }, 0.2):Play()
	end

	local circleOn = false
	local Context = Utility:validateContext({
		state = { Value = options.state, ExpectedType = "boolean" },
		callback = { Value = options.callback, ExpectedType = "function" },
		switchOff = { Value = function()
			tweenToggleAssets(Theme.SecondaryBackgroundColor, Theme.PrimaryBackgroundColor, Vector2.new(0, 0.5), UDim2.fromScale(0, 0.5))
			circleOn = false
		end, ExpectedType = "function" },
		switchOn = { Value = function()
			tweenToggleAssets(Theme.PrimaryColor, Theme.TertiaryBackgroundColor, Vector2.new(1, 0.5), UDim2.fromScale(1, 0.5))
			circleOn = true
		end, ExpectedType = "function" },
	})

	local ToggleObj = Modules.Toggle.new(Context)
	ToggleObj:updateState({ state = options.state })
	TextButton.MouseButton1Down:Connect(ToggleObj:switch())

	Theme:registerToObjects({
		{ object = TextLabel, property = "TextColor3", theme = { "SecondaryTextColor" } },
		{ object = Background, property = "BackgroundColor3", theme = { "PrimaryColor", "SecondaryBackgroundColor" } },
		{ object = Circle, property = "BackgroundColor3", theme = { "TertiaryBackgroundColor", "PrimaryBackgroundColor" }, circleOn = circleOn },
		{ object = ImageButton, property = "ImageColor3", theme = { "SecondaryTextColor" } },
	})

	local api = {
		getState = function() return Context.state end,
		updateState = function(_, opts) ToggleObj:updateState(opts) end,
	}

	shared.Flags.Toggle[options.text] = api
	return self:createAddons(options.text, ImageButton, scrollingFrame, api)
end

function Library:createSlider(options, parent, scrollingFrame)
	options = options or {}
	Utility:validateOptions(options, {
		text = { Default = "Slider", ExpectedType = "string" },
		min = { Default = 0, ExpectedType = "number" },
		max = { Default = 100, ExpectedType = "number" },
		step = { Default = 1, ExpectedType = "number" },
		callback = { Default = function() end, ExpectedType = "function" },
	})

	options.default = options.default or options.min
	options.value = options.default
	scrollingFrame = self.ScrollingFrame or scrollingFrame

	local Slider = Assets.Elements.Slider:Clone()
	Slider.Visible = true
	Slider.Parent = parent or self.Section

	local Line = Slider.Line
	local TextButton = Slider.TextButton
	local Fill = Line.Fill
	local TextLabel = TextButton.TextLabel
	TextLabel.Text = options.text

	local ImageButton = TextLabel.ImageButton
	local TextBox = TextLabel.TextBox
	local Circle = Fill.Circle
	local InnerCircle = Circle.InnerCircle
	local CurrentValueLabel = Circle.TextButton.CurrentValueLabel

	local function tweenSliderInfoAssets(transparency)
		local textBoundsX = math.clamp(CurrentValueLabel.TextBounds.X + 14, 10, 200)
		Utility:tween(CurrentValueLabel, {
			Size = UDim2.fromOffset(textBoundsX, 20),
			BackgroundTransparency = transparency,
			TextTransparency = transparency,
		}):Play()
	end

	local Context = Utility:validateContext({
		min = { Value = options.min, ExpectedType = "number" },
		max = { Value = options.max, ExpectedType = "number" },
		step = { Value = options.step, ExpectedType = "number" },
		value = { Value = options.default, ExpectedType = "number" },
		callback = { Value = options.callback, ExpectedType = "function" },
		Line = { Value = Line, ExpectedType = "Instance" },
		TextBox = { Value = TextBox, ExpectedType = "Instance" },
		Library = { Value = Library, ExpectedType = "table" },
		CurrentValueLabel = { Value = CurrentValueLabel, ExpectedType = "Instance" },
		Connections = { Value = Connections, ExpectedType = "table" },
		autoSizeTextBox = { Value = function()
			local textBoundsX = math.clamp(TextBox.TextBounds.X + 14, 10, 200)
			Utility:tween(TextBox, { Size = UDim2.fromOffset(textBoundsX, 20) }, 0.2):Play()
		end, ExpectedType = "function" },
		updateFill = { Value = function(sizeX)
			Utility:tween(Fill, { Size = UDim2.fromScale(sizeX, 1) }, 0.2):Play()
		end, ExpectedType = "function" },
		showInfo = { Value = function() tweenSliderInfoAssets(0) end, ExpectedType = "function" },
		dontShowInfo = { Value = function() tweenSliderInfoAssets(1) end, ExpectedType = "function" },
	})

	local SliderObj = Modules.Slider.new(Context)
	SliderObj:handleSlider()

	Theme:registerToObjects({
		{ object = TextLabel, property = "TextColor3", theme = { "SecondaryTextColor" } },
		{ object = Line, property = "BackgroundColor3", theme = { "SecondaryBackgroundColor" } },
		{ object = Fill, property = "BackgroundColor3", theme = { "PrimaryColor" } },
		{ object = Circle, property = "BackgroundColor3", theme = { "PrimaryColor" } },
		{ object = ImageButton, property = "ImageColor3", theme = { "SecondaryTextColor" } },
		{ object = TextBox, property = "BackgroundColor3", theme = { "SecondaryBackgroundColor" } },
		{ object = TextBox, property = "TextColor3", theme = { "SecondaryTextColor" } },
		{ object = CurrentValueLabel, property = "TextColor3", theme = { "TertiaryBackgroundColor" } },
		{ object = CurrentValueLabel, property = "BackgroundColor3", theme = { "PrimaryColor" } },
		{ object = InnerCircle, property = "BackgroundColor3", theme = { "TertiaryBackgroundColor" } },
	})

	Fill.BackgroundColor3 = Theme.PrimaryColor
	Circle.BackgroundColor3 = Theme.PrimaryColor
	InnerCircle.BackgroundColor3 = Theme.TertiaryBackgroundColor
	CurrentValueLabel.BackgroundColor3 = Theme.PrimaryColor

	local api = {
		getValue = function() return Context.value end,
		updateValue = function(_, opts) SliderObj:updateValue(opts) end,
	}

	shared.Flags.Slider[options.text] = api
	return self:createAddons(options.text, ImageButton, scrollingFrame, api)
end

function Library:createPicker(options, parent, scrollingFrame, isPickerBoolean)
	options = options or {}
	Utility:validateOptions(options, {
		text = { Default = "Picker", ExpectedType = "string" },
		default = { Default = Color3.fromRGB(228, 28, 46), ExpectedType = "Color3" },
		color = { Default = Color3.fromRGB(228, 28, 46), ExpectedType = "Color3" },
		callback = { Default = function() end, ExpectedType = "function" },
	})

	isPickerBoolean = isPickerBoolean or false
	options.color = options.default
	scrollingFrame = self.ScrollingFrame or scrollingFrame

	local Picker = Assets.Elements.Picker:Clone()
	Picker.Visible = true
	Picker.Parent = parent or self.Section

	local TextLabel = Picker.TextLabel
	TextLabel.Text = options.text

	local ImageButton = TextLabel.ImageButton
	local Background = TextLabel.Background
	local TextButton = Background.TextButton

	local ColorPicker = Assets.Elements.ColorPicker:Clone()
	ColorPicker.Parent = Popups

	local ColorPickerTransparentObjects = Utility:getTransparentObjects(ColorPicker)
	for _, data in ipairs(ColorPickerTransparentObjects) do
		data.object[data.property] = 1
	end

	local Inner = ColorPicker.Inner
	local HSV = Inner.HSV
	local Slider = Inner.Slider
	local Submit = Inner.Submit
	local Hex = Inner.HexAndRGB.Hex
	local RGB = Inner.HexAndRGB.RGB

	local PopupContext = Utility:validateContext({
		Popup = { Value = ColorPicker, ExpectedType = "Instance" },
		Target = { Value = Background, ExpectedType = "Instance" },
		Library = { Value = Library, ExpectedType = "table" },
		TransparentObjects = { Value = ColorPickerTransparentObjects, ExpectedType = "table" },
		Popups = { Value = Popups, ExpectedType = "Instance" },
		isPicker = { Value = isPickerBoolean, ExpectedType = "boolean" },
		ScrollingFrame = { Value = scrollingFrame, ExpectedType = "Instance" },
		PositionPadding = { Value = 25, ExpectedType = "number" },
		Connections = { Value = Connections, ExpectedType = "table" },
		SizePadding = { Value = 14, ExpectedType = "number" },
	})

	local Popup = Modules.Popup.new(PopupContext)
	TextButton.MouseButton1Down:Connect(Popup:togglePopup())
	Popup:hidePopupOnClickingOutside()

	local ColorPickerContext = Utility:validateContext({
		ColorPicker = { Value = ColorPicker, ExpectedType = "Instance" },
		Hex = { Value = Hex, ExpectedType = "Instance" },
		RGB = { Value = RGB, ExpectedType = "Instance" },
		Slider = { Value = Slider, ExpectedType = "Instance" },
		HSV = { Value = HSV, ExpectedType = "Instance" },
		Submit = { Value = Submit, ExpectedType = "Instance" },
		Background = { Value = Background, ExpectedType = "Instance" },
		Connections = { Value = Connections, ExpectedType = "table" },
		color = { Value = options.color, ExpectedType = "Color3" },
		callback = { Value = options.callback, ExpectedType = "function" },
		submitAnimation = { Value = function()
			Utility:tween(Submit.TextLabel, { BackgroundTransparency = 0, TextColor3 = Theme.PrimaryColor, TextTransparency = 0 }, 0.2):Play()
			task.delay(0.2, function()
				Utility:tween(Submit.TextLabel, { TextColor3 = Theme.SecondaryTextColor, TextTransparency = 0, BackgroundTransparency = 0.3 }, 0.2):Play()
			end)
		end, ExpectedType = "function" },
		hoveringOn = { Value = function()
			Utility:tween(Submit.TextLabel, { BackgroundTransparency = 0.3, TextColor3 = Theme.PrimaryColor, TextTransparency = 0.3 }, 0.2):Play()
		end, ExpectedType = "function" },
		hoveringOff = { Value = function()
			Utility:tween(Submit.TextLabel, { BackgroundTransparency = 0, TextColor3 = Theme.SecondaryTextColor, TextTransparency = 0 }, 0.2):Play()
		end, ExpectedType = "function" },
	})

	Theme:registerToObjects({
		{ object = TextLabel, property = "TextColor3", theme = { "SecondaryTextColor" } },
		{ object = ColorPicker, property = "BackgroundColor3", theme = { "Line" } },
		{ object = ImageButton, property = "ImageColor3", theme = { "SecondaryTextColor" } },
		{ object = Inner, property = "BackgroundColor3", theme = { "PrimaryBackgroundColor" } },
		{ object = Submit, property = "BackgroundColor3", theme = { "SecondaryBackgroundColor" } },
		{ object = Hex, property = "BackgroundColor3", theme = { "SecondaryBackgroundColor" } },
		{ object = RGB, property = "BackgroundColor3", theme = { "SecondaryBackgroundColor" } },
		{ object = Submit.TextLabel, property = "BackgroundColor3", theme = { "SecondaryBackgroundColor" } },
	})

	local ColorPickerObj = Modules.ColorPicker.new(ColorPickerContext)
	ColorPickerObj:handleColorPicker()

	local api = {
		getColor = function() return ColorPickerContext.color end,
		updateColor = function(_, opts) ColorPickerObj:updateColor(opts) end,
	}

	shared.Flags.ColorPicker[options.text] = api
	return self:createAddons(options.text, ImageButton, scrollingFrame, api)
end

function Library:createDropdown(options, parent, scrollingFrame)
	options = options or {}
	Utility:validateOptions(options, {
		text = { Default = "Dropdown", ExpectedType = "string" },
		list = { Default = { "Option 1", "Option 2" }, ExpectedType = "table" },
		default = { Default = {}, ExpectedType = "table" },
		multiple = { Default = false, ExpectedType = "boolean" },
		callback = { Default = function() end, ExpectedType = "function" },
	})

	scrollingFrame = self.ScrollingFrame or scrollingFrame
	local Dropdown = Assets.Elements.Dropdown:Clone()
	Dropdown.Visible = true
	Dropdown.Parent = parent or self.Section

	local TextLabel = Dropdown.TextLabel
	TextLabel.Text = options.text

	local ImageButton = TextLabel.ImageButton
	local Box = Dropdown.Box
	local TextButton = Box.TextButton
	TextButton.Text = options.default[1] ~= nil and table.concat(options.default, ", ") or "None"

	local List = Dropdown.List
	local Inner = List.Inner
	local DropButtons = Inner.ScrollingFrame
	local Search = Inner.TextBox

	DropButtons.UIListLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
		local clampedH = math.clamp(Inner.UIListLayout.AbsoluteContentSize.Y, 0, 210)
		DropButtons.CanvasSize = UDim2.new(0, 0, 0, DropButtons.UIListLayout.AbsoluteContentSize.Y + Inner.UIListLayout.Padding.Offset)
		DropButtons.Size = UDim2.new(1, 0, 0, math.clamp(DropButtons.UIListLayout.AbsoluteContentSize.Y + Inner.UIListLayout.Padding.Offset, 0, 164))

		if List.Size.Y.Offset > 0 then
			Utility:tween(List, { Size = UDim2.new(1, 0, 0, clampedH) }, 0.2):Play()
			for index, value in ipairs(self.DropdownSizes) do
				if value.object == Dropdown then
					scrollingFrame.CanvasSize = scrollingFrame.CanvasSize - value.size + UDim2.new(0, 0, 0, clampedH)
					Library.DropdownSizes[index] = { object = Dropdown, size = UDim2.new(0, 0, 0, clampedH) }
					break
				end
			end
		end
	end)

	local function toggleList()
		local clampedH = math.clamp(Inner.UIListLayout.AbsoluteContentSize.Y, 0, 210)
		if List.Size.Y.Offset <= 0 then
			for index = #Library.DropdownSizes, 1, -1 do
				local value = Library.DropdownSizes[index]
				if value.object ~= Dropdown then
					scrollingFrame.CanvasSize = scrollingFrame.CanvasSize - value.size
					table.remove(Library.DropdownSizes, index)
				end
			end

			for _, object in ipairs(scrollingFrame:GetDescendants()) do
				if object.Name == "Section" then object.ZIndex = 1 end
				if object.Name == "List" and object ~= List then
					object.Parent.ZIndex = 1
					Utility:tween(object, { Size = UDim2.new(1, 0, 0, 0) }, 0.2):Play()
				end
			end

			for _, object in ipairs(Popups:GetDescendants()) do
				if object.Name == "List" and object ~= List then
					object.Parent.ZIndex = 1
					Utility:tween(object, { Size = UDim2.new(1, 0, 0, 0) }, 0.2):Play()
				end
			end

			Dropdown.ZIndex = 2
			if self.Section then self.Section.Parent.ZIndex = 2 end

			Utility:tween(List, { Size = UDim2.new(1, 0, 0, clampedH) }, 0.2):Play()
			table.insert(Library.DropdownSizes, { object = Dropdown, size = UDim2.new(0, 0, 0, clampedH) })
			scrollingFrame.CanvasSize = scrollingFrame.CanvasSize + UDim2.new(0, 0, 0, clampedH)
		else
			Utility:tween(List, { Size = UDim2.new(1, 0, 0, 0) }, 0.2):Play()
			for index = #Library.DropdownSizes, 1, -1 do
				if Library.DropdownSizes[index].object == Dropdown then
					scrollingFrame.CanvasSize = scrollingFrame.CanvasSize - Library.DropdownSizes[index].size
					table.remove(Library.DropdownSizes, index)
				end
			end
		end
	end

	local function createDropButton(value)
		local DropButton = Assets.Elements.DropButton:Clone()
		DropButton.Visible = true
		DropButton.Parent = DropButtons

		local TextButtonItem = DropButton.TextButton
		local BackgroundItem = TextButtonItem.Background
		local Checkmark = TextButtonItem.Checkmark
		local ItemLabel = DropButton.TextLabel
		ItemLabel.Text = tostring(value)

		Theme:registerToObjects({
			{ object = ItemLabel, property = "TextColor3", theme = { "SecondaryTextColor" } },
			{ object = BackgroundItem, property = "BackgroundColor3", theme = { "PrimaryColor", "SecondaryBackgroundColor" } },
			{ object = Checkmark, property = "ImageColor3", theme = { "TertiaryBackgroundColor" } },
		})

		return TextButtonItem
	end

	local function tweenDropButton(dropButton, backgroundColor, imageTransparency)
		Utility:tween(dropButton.Background, { BackgroundColor3 = backgroundColor }, 0.2, "Circular", "InOut"):Play()
		Utility:tween(dropButton.Checkmark, { ImageTransparency = imageTransparency }, 0.3):Play()
	end

	local Context = Utility:validateContext({
		text = { Value = options.text, ExpectedType = "string" },
		default = { Value = options.default, ExpectedType = "table" },
		list = { Value = options.list, ExpectedType = "table" },
		callback = { Value = options.callback, ExpectedType = "function" },
		TextButton = { Value = TextButton, ExpectedType = "Instance" },
		DropButtons = { Value = DropButtons, ExpectedType = "Instance" },
		createDropButton = { Value = createDropButton, ExpectedType = "function" },
		ScrollingFrame = { Value = scrollingFrame, ExpectedType = "Instance" },
		multiple = { Value = options.multiple, ExpectedType = "boolean" },
		tweenDropButtonOn = { Value = function(dropButton) tweenDropButton(dropButton, Theme.PrimaryColor, 0) end, ExpectedType = "function" },
		tweenDropButtonOff = { Value = function(dropButton) tweenDropButton(dropButton, Theme.SecondaryBackgroundColor, 1) end, ExpectedType = "function" },
	})

	TextButton.MouseButton1Down:Connect(toggleList)

	Search:GetPropertyChangedSignal("Text"):Connect(function()
		for _, dropButton in ipairs(DropButtons:GetChildren()) do
			if dropButton:IsA("Frame") then
				dropButton.Visible = (Search.Text == "") or (string.find(string.lower(dropButton.TextLabel.Text), string.lower(Search.Text), 1, true) ~= nil)
			end
		end
	end)

	local DropdownObj = Modules.Dropdown.new(Context)
	DropdownObj:handleDropdown()

	Theme:registerToObjects({
		{ object = ImageButton, property = "ImageColor3", theme = { "SecondaryTextColor" } },
		{ object = TextLabel, property = "TextColor3", theme = { "SecondaryTextColor" } },
		{ object = Box, property = "BackgroundColor3", theme = { "SecondaryBackgroundColor" } },
		{ object = TextButton, property = "TextColor3", theme = { "SecondaryTextColor" } },
		{ object = List, property = "BackgroundColor3", theme = { "Line" } },
		{ object = Inner, property = "BackgroundColor3", theme = { "PrimaryBackgroundColor" } },
		{ object = Search, property = "TextColor3", theme = { "SecondaryTextColor" } },
		{ object = Search, property = "PlaceholderColor3", theme = { "SecondaryTextColor" } },
		{ object = Search, property = "BackgroundColor3", theme = { "SecondaryBackgroundColor" } },
		{ object = Search.Parent, property = "BackgroundColor3", theme = { "SecondaryBackgroundColor" } },
	})

	List.BackgroundColor3 = Theme.Line
	Inner.BackgroundColor3 = Theme.PrimaryBackgroundColor
	Box.BackgroundColor3 = Theme.SecondaryBackgroundColor
	Search.BackgroundColor3 = Theme.SecondaryBackgroundColor

	local api = {
		getList = function() return Context.list end,
		getValue = function() return DropdownObj:getValue() end,
		updateList = function(_, opts) DropdownObj:updateList(opts) end,
	}

	shared.Flags.Dropdown[options.text] = api
	return self:createAddons(options.text, ImageButton, scrollingFrame, api)
end

function Library:createTextLabel(options, parent)
	options = options or {}
	Utility:validateOptions(options, {
		text = { Default = "Label", ExpectedType = "string" },
		fontSize = { Default = 14, ExpectedType = "number" },
		textColor = { Default = Theme.PrimaryTextColor, ExpectedType = "Color3" },
		alignment = { Default = Enum.TextXAlignment.Center, ExpectedType = "EnumItem" },
	})

	local txtTable = {}
	local TextLabel = Instance.new("TextLabel")
	TextLabel.Parent = parent and parent.Section or self.Section
	TextLabel.Text = options.text
	TextLabel.Font = Enum.Font.MontserratMedium
	TextLabel.TextSize = options.fontSize
	TextLabel.TextColor3 = options.textColor
	TextLabel.TextXAlignment = options.alignment
	TextLabel.BackgroundTransparency = 1
	TextLabel.BackgroundColor3 = Theme.SecondaryBackgroundColor
	TextLabel.BorderSizePixel = 1
	TextLabel.BorderColor3 = Theme.PrimaryColor
	TextLabel.Size = UDim2.new(1, 0, 0, options.fontSize + 6)

	Theme:registerToObjects({
		{ object = TextLabel, property = "TextColor3", theme = { "PrimaryTextColor" } },
	})

	function txtTable.UpdateLabel(newText)
		TextLabel.Text = tostring(newText)
	end

	return txtTable
end

function Library:createKeybind(options, parent, scrollingFrame)
	options = options or {}
	Utility:validateOptions(options, {
		text = { Default = "Keybind", ExpectedType = "string" },
		default = { Default = "None", ExpectedType = "string" },
		onHeld = { Default = false, ExpectedType = "boolean" },
		callback = { Default = function() end, ExpectedType = "function" },
	})

	scrollingFrame = self.ScrollingFrame or scrollingFrame
	local Keybind = Assets.Elements.Keybind:Clone()
	Keybind.Visible = true
	Keybind.Parent = parent or self.Section

	local TextLabel = Keybind.TextLabel
	TextLabel.Text = options.text

	local ImageButton = TextLabel.ImageButton
	local Background = TextLabel.Background
	local TextButton = Background.TextButton

	if not table.find(self.Exclusions, options.default) then
		TextButton.Text = options.default
	else
		TextButton.Text = "None"
	end

	if options.default ~= "None" then
		table.insert(Exclusions, options.default)
	end

	local Context = Utility:validateContext({
		default = { Value = options.default, ExpectedType = "string" },
		callback = { Value = options.callback, ExpectedType = "function" },
		Background = { Value = Background, ExpectedType = "Instance" },
		TextButton = { Value = TextButton, ExpectedType = "Instance" },
		Connections = { Value = Connections, ExpectedType = "table" },
		Library = { Value = Library, ExpectedType = "table" },
		onHeld = { Value = options.onHeld, ExpectedType = "boolean" },
		Exclusions = { Value = Exclusions, ExpectedType = "table" },
		autoSizeBackground = { Value = function()
			local textBoundsX = math.clamp(TextButton.TextBounds.X + 14, 10, 200)
			Utility:tween(Background, { Size = UDim2.fromOffset(textBoundsX, 20) }, 0.2):Play()
		end, ExpectedType = "function" },
	})

	local KeybindObj = Modules.Keybind.new(Context)
	KeybindObj:handleKeybind()

	Theme:registerToObjects({
		{ object = TextLabel, property = "TextColor3", theme = { "SecondaryTextColor" } },
		{ object = ImageButton, property = "ImageColor3", theme = { "SecondaryTextColor" } },
		{ object = Background, property = "BackgroundColor3", theme = { "SecondaryBackgroundColor" } },
		{ object = TextButton, property = "TextColor3", theme = { "SecondaryTextColor" } },
	})

	local api = {
		getKeybind = function() return TextButton.Text end,
		updateKeybind = function(_, opts) KeybindObj:updateKeybind(opts) end,
	}

	shared.Flags.Keybind[options.text] = api
	return self:createAddons(options.text, ImageButton, scrollingFrame, api)
end

function Library:createButton(options, parent, scrollingFrame)
	options = options or {}
	Utility:validateOptions(options, {
		text = { Default = "Button", ExpectedType = "string" },
		callback = { Default = function() end, ExpectedType = "function" },
	})

	scrollingFrame = self.ScrollingFrame or scrollingFrame
	local Button = Assets.Elements.Button:Clone()
	Button.Visible = true
	Button.Parent = parent or self.Section

	local BackgroundBtn = Button.Background
	local TextButton = BackgroundBtn.TextButton
	TextButton.Text = options.text

	TextButton.MouseButton1Down:Connect(function()
		Utility:tween(BackgroundBtn, { BackgroundTransparency = 0 }, 0.2):Play()
		Utility:tween(TextButton, { TextColor3 = Theme.PrimaryColor, TextTransparency = 0 }, 0.2):Play()

		task.delay(0.2, function()
			Utility:tween(TextButton, { TextColor3 = Theme.SecondaryTextColor, TextTransparency = 0 }, 0.2):Play()
			Utility:tween(BackgroundBtn, { BackgroundTransparency = 0.3 }, 0.2):Play()
		end)

		options.callback()
	end)

	BackgroundBtn.MouseEnter:Connect(function()
		Utility:tween(BackgroundBtn, { BackgroundTransparency = 0.3 }, 0.2):Play()
		Utility:tween(TextButton, { TextColor3 = Theme.PrimaryColor, TextTransparency = 0.3 }, 0.2):Play()
	end)

	BackgroundBtn.MouseLeave:Connect(function()
		Utility:tween(BackgroundBtn, { BackgroundTransparency = 0 }, 0.2):Play()
		Utility:tween(TextButton, { TextColor3 = Theme.SecondaryTextColor, TextTransparency = 0 }, 0.2):Play()
	end)

	Theme:registerToObjects({
		{ object = BackgroundBtn, property = "BackgroundColor3", theme = { "SecondaryBackgroundColor" } },
		{ object = TextButton, property = "TextColor3", theme = { "SecondaryTextColor" } },
	})
end

function Library:createTextBox(options, parent, scrollingFrame)
	options = options or {}
	Utility:validateOptions(options, {
		text = { Default = "Textbox", ExpectedType = "string" },
		default = { Default = "", ExpectedType = "string" },
		callback = { Default = function() end, ExpectedType = "function" },
	})

	scrollingFrame = self.ScrollingFrame or scrollingFrame
	local TextBoxFrame = Assets.Elements.TextBox:Clone()
	TextBoxFrame.Visible = true
	TextBoxFrame.Parent = parent or self.Section

	local TextLabel = TextBoxFrame.TextLabel
	TextLabel.Text = options.text

	local ImageButton = TextLabel.ImageButton
	local Box = TextLabel.TextBox
	Box.Text = options.default

	local Context = Utility:validateContext({
		default = { Value = options.default, ExpectedType = "string" },
		callback = { Value = options.callback, ExpectedType = "function" },
		TextBox = { Value = Box, ExpectedType = "Instance" },
		autoSizeTextBox = { Value = function()
			local textBoundsX = math.clamp(Box.TextBounds.X + 14, 0, 140)
			Utility:tween(Box, { Size = UDim2.fromOffset(textBoundsX, 20) }, 0.2):Play()
		end, ExpectedType = "function" },
	})

	local TextBoxObj = Modules.TextBox.new(Context)
	TextBoxObj:handleTextBox()

	Theme:registerToObjects({
		{ object = TextLabel, property = "TextColor3", theme = { "SecondaryTextColor" } },
		{ object = Box, property = "TextColor3", theme = { "SecondaryTextColor" } },
		{ object = Box, property = "BackgroundColor3", theme = { "SecondaryBackgroundColor" } },
	})

	local api = {
		getText = function() return Box.Text end,
		updateText = function(_, opts)
			Box.Text = (opts and opts.text) or ""
			Context.callback(Box.Text)
		end,
	}

	shared.Flags.TextBox[options.text] = api
	return self:createAddons(options.text, ImageButton, scrollingFrame, api)
end

local ChildRemoved = false
function Library:notify(options)
	options = options or {}
	Utility:validateOptions(options, {
		title = { Default = "KeliBuild", ExpectedType = "string" },
		text = { Default = "Operation complete.", ExpectedType = "string" },
		duration = { Default = 3, ExpectedType = "number" },
		maxSizeX = { Default = 300, ExpectedType = "number" },
		scaleX = { Default = 0.165, ExpectedType = "number" },
		sizeY = { Default = 100, ExpectedType = "number" },
	})

	local Notification = Assets.Elements.Notification:Clone()
	Notification.Visible = true
	Notification.Parent = ScreenGui.Notifications
	Notification.Size = UDim2.new(options.scaleX, 0, 0, options.sizeY)
	Notification.UISizeConstraint.MaxSize = Vector2.new(options.maxSizeX, 9e9)

	local TitleLbl = Notification.Title
	TitleLbl.Text = options.title

	local BodyLbl = Notification.Body
	BodyLbl.Text = options.text

	local LineObj = Notification.Line
	local NotificationTransparentObjects = Utility:getTransparentObjects(Notification)

	for _, data in ipairs(NotificationTransparentObjects) do
		data.object[data.property] = 1
	end
	Notification.BackgroundTransparency = 1

	for _, data in ipairs(NotificationTransparentObjects) do
		Utility:tween(data.object, { [data.property] = 0 }, 0.2):Play()
	end
	Utility:tween(Notification, { BackgroundTransparency = 0 }, 0.2):Play()

	local function layoutNotifications()
		local notificationPosition = -24
		local notificationSize = 0
		local PADDING_Y = 14
		for index, notif in ipairs(ScreenGui.Notifications:GetChildren()) do
			if index == 1 then
				notificationSize = notif.AbsoluteSize.Y
				Utility:tween(notif, { Position = UDim2.new(1, -24, 1, notificationPosition) }, 0.2):Play()
			else
				notificationPosition -= notificationSize + PADDING_Y
				notificationSize = notif.Size.Y.Offset
				Utility:tween(notif, { Position = UDim2.new(1, -24, 1, notificationPosition) }, 0.2):Play()
			end
		end
	end

	layoutNotifications()

	if not ChildRemoved then
		ScreenGui.Notifications.ChildRemoved:Connect(function()
			layoutNotifications()
		end)
		ChildRemoved = true
	end

	task.delay(options.duration, function()
		if Notification and Notification.Parent then
			for _, data in ipairs(Utility:getTransparentObjects(Notification)) do
				Utility:tween(data.object, { [data.property] = 1 }, 0.2):Play()
			end
			Utility:tween(Notification, { BackgroundTransparency = 1 }, 0.2):Play()
			task.wait(0.2)
			if Notification and Notification.Parent then
				Notification:Destroy()
			end
		end
	end)

	Theme:registerToObjects({
		{ object = Notification, property = "BackgroundColor3", theme = { "SecondaryBackgroundColor" } },
		{ object = TitleLbl, property = "BackgroundColor3", theme = { "PrimaryBackgroundColor" } },
		{ object = TitleLbl, property = "TextColor3", theme = { "PrimaryTextColor" } },
		{ object = LineObj, property = "BackgroundColor3", theme = { "Line" } },
		{ object = BodyLbl, property = "TextColor3", theme = { "SecondaryTextColor" } },
	})
end

function Library:createManager(options)
	options = options or {}
	Utility:validateOptions(options, {
		folderName = { Default = "KeliBuild", ExpectedType = "string" },
		icon = { Default = "124718082122263", ExpectedType = "string" },
	})

	ensureFolder(options.folderName)
	ensureFolder(options.folderName .. "/Theme")

	local function getJsons()
		local jsons = {}
		if typeof(listfiles) == "function" then
			pcall(function()
				for _, file in ipairs(listfiles(options.folderName)) do
					if not string.match(file, "Theme") and not string.match(file, "autoload") then
						local clean = file:match("([^/\\]+)$") or file
						clean = string.gsub(clean, "%.json$", "")
						table.insert(jsons, clean)
					end
				end
			end)
		end
		return jsons
	end

	local function getThemeJsons()
		local themeJsons = {}
		if typeof(listfiles) == "function" then
			pcall(function()
				for _, file in ipairs(listfiles(options.folderName .. "/Theme")) do
					local clean = file:match("([^/\\]+)$") or file
					clean = string.gsub(clean, "%.json$", "")
					table.insert(themeJsons, clean)
				end
			end)
		end
		return themeJsons
	end

	local themeKeys = {
		"Line", "PrimaryColor", "PrimaryTextColor", "SecondaryTextColor",
		"PrimaryBackgroundColor", "SecondaryBackgroundColor", "TertiaryBackgroundColor",
		"ScrollingBarImageColor", "TabBackgroundColor",
	}

	local function getSavedData()
		local SavedData = {
			Dropdown = {},
			Toggle = {},
			Keybind = {},
			Slider = {},
			TextBox = {},
			ColorPicker = {},
		}

		for elementType, elementData in pairs(shared.Flags) do
			for elementName, addon in pairs(elementData) do
				if elementType == "Dropdown" and typeof(addon) == "table" and addon.getList and addon.getValue then
					SavedData.Dropdown[elementName] = { list = addon:getList(), value = addon:getValue() }
				elseif elementType == "Toggle" and typeof(addon) == "table" and addon.getState then
					SavedData.Toggle[elementName] = { state = addon:getState() }
				elseif elementType == "Slider" and typeof(addon) == "table" and addon.getValue then
					SavedData.Slider[elementName] = { value = addon:getValue() }
				elseif elementType == "Keybind" and typeof(addon) == "table" and addon.getKeybind then
					SavedData.Keybind[elementName] = { keybind = addon:getKeybind() }
				elseif elementType == "TextBox" and typeof(addon) == "table" and addon.getText then
					SavedData.TextBox[elementName] = { text = addon:getText() }
				elseif not table.find(themeKeys, elementName) and elementType == "ColorPicker" and typeof(addon) == "table" and addon.getColor then
					local c = addon:getColor()
					SavedData.ColorPicker[elementName] = { color = { c.R * 255, c.G * 255, c.B * 255 } }
				end
			end
		end

		return SavedData
	end

	local function getThemeData()
		local SavedData = { ColorPicker = {} }
		for elementType, elementData in pairs(shared.Flags) do
			if elementType == "ColorPicker" then
				for elementName, addon in pairs(elementData) do
					if table.find(themeKeys, elementName) and typeof(addon) == "table" and addon.getColor then
						local c = addon:getColor()
						SavedData.ColorPicker[elementName] = { color = { c.R * 255, c.G * 255, c.B * 255 } }
					end
				end
			end
		end
		return SavedData
	end

	local function loadSaveConfig(fileName)
		if typeof(isfile) ~= "function" or typeof(readfile) ~= "function" then return end
		local path = options.folderName .. "/" .. fileName .. ".json"
		if not isfile(path) then return end
		local ok, decoded = pcall(function()
			return HttpService:JSONDecode(readfile(path))
		end)
		if not ok or type(decoded) ~= "table" then return end

		for elementType, elementData in pairs(shared.Flags) do
			for elementName, _ in pairs(elementData) do
				if elementType == "Dropdown" and decoded.Dropdown and decoded.Dropdown[elementName] and elementName ~= "Configs" then
					local entry = decoded.Dropdown[elementName]
					local def = type(entry.value) == "table" and entry.value or (entry.value and { entry.value } or {})
					shared.Flags.Dropdown[elementName]:updateList({ list = entry.list or {}, default = def })
				elseif elementType == "Toggle" and decoded.Toggle and decoded.Toggle[elementName] then
					shared.Flags.Toggle[elementName]:updateState({ state = decoded.Toggle[elementName].state })
				elseif elementType == "Slider" and decoded.Slider and decoded.Slider[elementName] then
					shared.Flags.Slider[elementName]:updateValue({ value = decoded.Slider[elementName].value })
				elseif elementType == "Keybind" and decoded.Keybind and decoded.Keybind[elementName] then
					shared.Flags.Keybind[elementName]:updateKeybind({ bind = decoded.Keybind[elementName].keybind })
				elseif elementType == "TextBox" and decoded.TextBox and decoded.TextBox[elementName] then
					shared.Flags.TextBox[elementName]:updateText({ text = decoded.TextBox[elementName].text })
				elseif elementType == "ColorPicker" and decoded.ColorPicker and decoded.ColorPicker[elementName] then
					local rgb = decoded.ColorPicker[elementName].color
					if type(rgb) == "table" and #rgb >= 3 then
						shared.Flags.ColorPicker[elementName]:updateColor({ color = Color3.fromRGB(rgb[1], rgb[2], rgb[3]) })
					end
				end
			end
		end
	end

	local function loadThemeConfig(fileName)
		if typeof(isfile) ~= "function" or typeof(readfile) ~= "function" then return end
		local path = options.folderName .. "/Theme/" .. fileName .. ".json"
		if not isfile(path) then return end
		local ok, decoded = pcall(function()
			return HttpService:JSONDecode(readfile(path))
		end)
		if not ok or type(decoded) ~= "table" or not decoded.ColorPicker then return end

		for elementName, data in pairs(decoded.ColorPicker) do
			if shared.Flags.ColorPicker[elementName] and type(data.color) == "table" and #data.color >= 3 then
				shared.Flags.ColorPicker[elementName]:updateColor({ color = Color3.fromRGB(data.color[1], data.color[2], data.color[3]) })
			end
		end
	end

	local UITab = Library:createTab({ text = "KeliBuild UI", icon = options.icon })
	local Page = UITab:createSubTab({ text = "Theme & Configs" })
	local SaveManager = Page:createSection({ position = "Right", text = "Save Manager" })
	local UISection = Page:createSection({ text = "UI Controls" })
	local ThemeManager = Page:createSection({ position = "Right", text = "Theme Manager" })

	for _, key in ipairs(themeKeys) do
		UISection:createPicker({
			text = key,
			default = Theme[key],
			callback = function(color)
				Theme:setTheme(key, color)
			end,
		})
	end

	UISection:createKeybind({
		text = "Hide KeliBuild",
		default = "Insert",
		callback = function()
			ScreenGui.Enabled = not ScreenGui.Enabled
		end,
	})

	UISection:createButton({
		text = "Destroy KeliBuild UI",
		callback = function()
			Library:destroy()
		end,
	})

	local configName = SaveManager:createTextBox({ text = "Config Name" })
	local Configs = SaveManager:createDropdown({ text = "Configs", list = getJsons() })

	SaveManager:createButton({
		text = "Create Config",
		callback = function()
			if typeof(writefile) ~= "function" then return end
			local name = configName:getText()
			if name == "" then return end
			local encoded = HttpService:JSONEncode(getSavedData())
			writefile(options.folderName .. "/" .. name .. ".json", encoded)
			local cur = Configs:getValue()
			Configs:updateList({ list = getJsons(), default = type(cur) == "table" and cur or (cur and { cur } or {}) })
		end,
	})

	SaveManager:createButton({
		text = "Save/Overwrite Config",
		callback = function()
			if typeof(writefile) ~= "function" then return end
			local cur = Configs:getValue()
			local chosen = type(cur) == "table" and cur[1] or cur
			if not chosen or chosen == "None" then return end
			local encoded = HttpService:JSONEncode(getSavedData())
			writefile(options.folderName .. "/" .. chosen .. ".json", encoded)
			Configs:updateList({ list = getJsons(), default = { chosen } })
		end,
	})

	SaveManager:createButton({
		text = "Load Config",
		callback = function()
			local cur = Configs:getValue()
			local chosen = type(cur) == "table" and cur[1] or cur
			if chosen and chosen ~= "None" then
				loadSaveConfig(chosen)
			end
		end,
	})

	SaveManager:createButton({
		text = "Set as Auto Load",
		callback = function()
			if typeof(writefile) ~= "function" then return end
			local cur = Configs:getValue()
			local chosen = type(cur) == "table" and cur[1] or cur
			if chosen and chosen ~= "None" then
				writefile(options.folderName .. "/autoload.txt", chosen)
			end
		end,
	})

	if typeof(isfile) == "function" and typeof(readfile) == "function" then
		local autoPath = options.folderName .. "/autoload.txt"
		if isfile(autoPath) then
			loadSaveConfig(readfile(autoPath))
		end
	end

	local themeConfigName = ThemeManager:createTextBox({ text = "Theme Config Name" })
	local ThemeConfigs = ThemeManager:createDropdown({ text = "Theme Configs", list = getThemeJsons() })

	ThemeManager:createButton({
		text = "Create Theme Config",
		callback = function()
			if typeof(writefile) ~= "function" then return end
			local name = themeConfigName:getText()
			if name == "" then return end
			local encoded = HttpService:JSONEncode(getThemeData())
			writefile(options.folderName .. "/Theme/" .. name .. ".json", encoded)
			local cur = ThemeConfigs:getValue()
			ThemeConfigs:updateList({ list = getThemeJsons(), default = type(cur) == "table" and cur or (cur and { cur } or {}) })
		end,
	})

	ThemeManager:createButton({
		text = "Save Theme Config",
		callback = function()
			if typeof(writefile) ~= "function" then return end
			local cur = ThemeConfigs:getValue()
			local chosen = type(cur) == "table" and cur[1] or cur
			if not chosen or chosen == "None" then return end
			local encoded = HttpService:JSONEncode(getThemeData())
			writefile(options.folderName .. "/Theme/" .. chosen .. ".json", encoded)
			ThemeConfigs:updateList({ list = getThemeJsons(), default = { chosen } })
		end,
	})

	ThemeManager:createButton({
		text = "Load Theme Config",
		callback = function()
			local cur = ThemeConfigs:getValue()
			local chosen = type(cur) == "table" and cur[1] or cur
			if chosen and chosen ~= "None" then
				loadThemeConfig(chosen)
			end
		end,
	})

	self.managerCreated = true
end

Theme:registerToObjects({
	{ object = Glow, property = "ImageColor3", theme = { "PrimaryBackgroundColor" } },
	{ object = Background, property = "BackgroundColor3", theme = { "SecondaryBackgroundColor" } },
	{ object = Line, property = "BackgroundColor3", theme = { "Line" } },
	{ object = Tabs, property = "BackgroundColor3", theme = { "PrimaryBackgroundColor" } },
	{ object = Filler, property = "BackgroundColor3", theme = { "PrimaryBackgroundColor" } },
	{ object = Title, property = "TextColor3", theme = { "PrimaryTextColor" } },
	{ object = Assets.Pages.Fade, property = "BackgroundColor3", theme = { "PrimaryBackgroundColor" } },
})

Utility:draggable(Library, Glow)
Utility:resizable(Library, Glow.Background.Pages.Resize, Glow)

task.spawn(function()
	while not Library.managerCreated do
		task.wait()
	end
	for _, addon in pairs(Library.Addons) do
		if addon.Parent == nil then
			addon:Destroy()
		end
	end
end)

return Library
--#endregion
