--#region UI (KeliBuild Repurposed Leny-UI)
local Players = cloneref(game:GetService("Players"))
local RunService = cloneref(game:GetService("RunService"))
local UserInputService = cloneref(game:GetService("UserInputService"))
local HttpService = cloneref(game:GetService("HttpService"))
local ReplicatedStorage = cloneref(game:GetService("ReplicatedStorage"))
local TextService = cloneref(game:GetService("TextService"))

local player = Players.LocalPlayer
local blockData = player:WaitForChild("Data")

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
	["Navigation.lua"] = [[local Navigation={}Navigation.__index=Navigation;function getFileName(url)return url:match(".+/([^/]+)$")or url end;function loadModule(Module)local fileName=getFileName(Module)if not isfile("CachedElements/"..fileName)then local mod=request({Url=Module,Method="GET"}).Body;task.wait(.5);writefile("CachedElements/"..fileName,mod)end;return loadstring(readfile("CachedElements/"..fileName))()end;local Utility=loadModule("https://raw.githubusercontent.com/tip52/Leny-UI/refs/heads/main/Modules/Utility.lua")local Popup=loadModule("https://raw.githubusercontent.com/tip52/Leny-UI/refs/heads/main/Modules/Popup.lua")function Navigation.new(context:table)local self=setmetatable(context,Navigation)Utility:validateKeys(self,{"ScrollingFrame","Pages","Page","tweenTabOn","tweenTabsOff","animation","hoverOn"})return self end;function Navigation:enableFirstTab()self.tweenTabOn()self.Page.Visible=true end;function Navigation:selectTab()local function showPage()for _,page in ipairs(self.Pages:GetChildren())do if string.match(page.Name,"Page")and page.Visible then page.Visible=false end end;self.Page.Visible=true;self.animation()end;local function tweenTabs()for _,tab in ipairs(self.ScrollingFrame:GetChildren())do if string.match(tab.Name,"Tab")then self.tweenTabsOff(tab)end end;self.tweenTabOn()end;return function()if self.Page.Visible then return end;Popup:hidePopups(false,self.Popups)showPage()tweenTabs()end end;function Navigation:hoverEffect(boolean)return function()if self.Page.Visible then return end;if boolean then self.hoverOn()else self.hoverOff()end end end;return Navigation]],
	["Popup.lua"] = [[local Popup={}Popup.__index=Popup;function getFileName(url)return url:match(".+/([^/]+)$")or url end;function loadModule(Module)local fileName=getFileName(Module)if not isfile("CachedElements/"..fileName)then local mod=request({Url=Module,Method="GET"}).Body;task.wait(.5);writefile("CachedElements/"..fileName,mod)end;return loadstring(readfile("CachedElements/"..fileName))()end;local UserInputService=game:GetService("UserInputService")local Utility=loadModule("https://raw.githubusercontent.com/tip52/Leny-UI/refs/heads/main/Modules/Utility.lua")function Popup.new(context:table)local self=setmetatable(context,Popup)local absoluteSize;absoluteSize=self.ScrollingFrame:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()if self.Popup and self.Popup:FindFirstChild("Inner")then if self.ScrollingFrame.Right.Visible then self.Popup.Size=UDim2.fromOffset((self.ScrollingFrame.AbsoluteSize.X-7)*0.5,self.Popup.Inner.UIListLayout.AbsoluteContentSize.Y+self.SizePadding)else self.Popup.Size=UDim2.fromOffset((self.ScrollingFrame.AbsoluteSize.X-7)*0.75,self.Popup.Inner.UIListLayout.AbsoluteContentSize.Y+self.SizePadding)end else absoluteSize:Disconnect()end end)self.Popup.Inner.UIListLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()if self.ScrollingFrame.Right.Visible then self.Popup.Size=UDim2.fromOffset((self.ScrollingFrame.AbsoluteSize.X-7)*0.5,self.Popup.Inner.UIListLayout.AbsoluteContentSize.Y+self.SizePadding)else self.Popup.Size=UDim2.fromOffset((self.ScrollingFrame.AbsoluteSize.X-7)*0.75,self.Popup.Inner.UIListLayout.AbsoluteContentSize.Y+self.SizePadding)end end)self.Popup:GetPropertyChangedSignal("AbsolutePosition"):Connect(function()local relativePosY=(self.Popup.AbsolutePosition.Y-self.ScrollingFrame.AbsolutePosition.Y)/self.ScrollingFrame.AbsoluteWindowSize.Y;if relativePosY<0 or relativePosY>1 then self:showPopup(false,1,0.2)end end)self.Target:GetPropertyChangedSignal("AbsolutePosition"):Connect(function()self.Popup.Position=UDim2.fromOffset(self.Target.AbsolutePosition.X,self.Target.AbsolutePosition.Y+self.PositionPadding)end)return self end;function Popup:hidePopupOnClickingOutside()local inputBegan=UserInputService.InputEnded:Connect(function(input,gameProcessedEvent)local addDropdownPadding=0;for _,v in pairs(self.Popup:GetDescendants())do if v.Name=="List"and v.Size.Y.Offset>0 then addDropdownPadding=v.Size.Y.Offset end end;if not gameProcessedEvent and(input.UserInputType==Enum.UserInputType.MouseButton1)then local widthPercent=(input.Position.X-self.Popup.AbsolutePosition.X)/self.Popup.AbsoluteSize.X;local lengthPercent=(input.Position.Y-self.Popup.AbsolutePosition.Y)/(self.Popup.AbsoluteSize.Y+addDropdownPadding);if widthPercent<0 or widthPercent>1 or lengthPercent<0 or lengthPercent>1 then if not self.Library.dragging and not self.Library.sliderDragging and self.Popup.BackgroundTransparency==0 then self:showPopup(false,1,0.2)end end end end);local touchEnded=UserInputService.TouchEnded:Connect(function(input,gameProcessedEvent)local addDropdownPadding=0;for _,v in pairs(self.Popup:GetDescendants())do if v.Name=="List"and v.Size.Y.Offset>0 then addDropdownPadding=v.Size.Y.Offset end end;if not gameProcessedEvent then local widthPercent=(input.Position.X-self.Popup.AbsolutePosition.X)/self.Popup.AbsoluteSize.X;local lengthPercent=(input.Position.Y-self.Popup.AbsolutePosition.Y)/(self.Popup.AbsoluteSize.Y+addDropdownPadding);if widthPercent<0 or widthPercent>1 or lengthPercent<0 or lengthPercent>1 then if not self.Library.dragging and not self.Library.sliderDragging and self.Popup.BackgroundTransparency==0 then self:showPopup(false,1,0.2)end end end end);table.insert(self.Library.Connections,touchEnded);table.insert(self.Library.Connections,inputBegan)end;function Popup:togglePopup()return function()if self.Popup.BackgroundTransparency>=0.9 then if not self.isPicker then self:hidePopups(true)end;self:showPopup(true,0,0)else self:showPopup(false,1,0.2)end end end;function Popup:updateTransparentObjects(newTransparentObjects)self.TransparentObjects=Utility:getTransparentObjects(newTransparentObjects)end;function Popup:hidePopups(objectCheck:boolean,popups)popups=self.Popups or popups;for _,data in pairs(Utility:getTransparentObjects(popups))do if(not objectCheck)or(objectCheck and data~=self.Popup)then Utility:tween(data.object,{[data.property]=1},0.2):Play()end end;for _,popup in pairs(popups:GetChildren())do if(not objectCheck)or(objectCheck and popup~=self.Popup)then task.delay(0.2,function()popup.Visible=false end)end end end;function Popup:showPopup(boolean,transparency:number,delayTime:number)for _,data in pairs(self.TransparentObjects)do Utility:tween(data.object,{[data.property]=transparency},0.2):Play()end;for _,colorPicker in ipairs(self.Popup.Parent:GetChildren())do if colorPicker.Name=="ColorPicker"and colorPicker.Visible then Utility:tween(colorPicker,{BackgroundTransparency=1},0.2):Play();for _,data in ipairs(Utility:getTransparentObjects(colorPicker))do Utility:tween(data.object,{[data.property]=1},0.2):Play()end end end;if self.Inner then Utility:tween(self.Inner,{BackgroundTransparency=transparency},0.2):Play()end;Utility:tween(self.Popup,{BackgroundTransparency=transparency},0.2):Play();task.delay(delayTime,function()self.Popup.Visible=boolean end)end;return Popup]],
	["Utility.lua"] = [[local Utility, TweenService, UserInputService = {}, game:GetService("TweenService"), game:GetService("UserInputService"); function Utility:tween(object, properties, duration, easingStyle, easingDirection) return TweenService:Create(object, TweenInfo.new(duration or 0.3, Enum.EasingStyle[easingStyle or "Circular"], Enum.EasingDirection[easingDirection or "Out"]), properties) end; function Utility:lookBeforeChildOfObject(indexFromLoop, object, specifiedObjectName) local Object = object:GetChildren()[indexFromLoop-1]; return Object and Object.Name == specifiedObjectName, Object end; function Utility:validateOptions(options, defaults) assert(type(options) == "table", "Expected options to be a table"); for key, value in pairs(defaults) do options[key] = options[key] or value.Default; assert(typeof(options[key]) == value.ExpectedType, "Expected '" .. key .. "' to be a " .. value.ExpectedType) end end; function Utility:validateContext(context) assert(type(context) == "table", "Expected context to be a table"); for key, tbl in pairs(context) do assert(typeof(tbl.Value) == tbl.ExpectedType, "Expected '" .. key .. "' to be a " .. tbl.ExpectedType); context[key] = tbl.Value end; return context end; function Utility:getTransparentObjects(objects) local TransparentObjects = {}; for _, object in ipairs(objects:GetDescendants()) do if object.Name ~= "CurrentValueLabel" and object.Name ~= "Checkmark" then local hasBackgroundTransparency, backgroundTransparencyValue = pcall(function() return object.BackgroundTransparency end); local hasTextTransparency, textTransparencyValue = pcall(function() return object.TextTransparency end); local hasImageTransparency, imageTransparencyValue = pcall(function() return object.ImageTransparency end); if hasBackgroundTransparency and backgroundTransparencyValue <= 0.1 then table.insert(TransparentObjects, {object = object, property = "BackgroundTransparency"}) end; if hasTextTransparency and textTransparencyValue <= 0.1 then table.insert(TransparentObjects, {object = object, property = "TextTransparency"}) end; if hasImageTransparency and imageTransparencyValue <= 0.1 then table.insert(TransparentObjects, {object = object, property = "ImageTransparency"}) end end end; return TransparentObjects end; function Utility:validateKeys(context, requiredKeys) for _, key in ipairs(requiredKeys) do assert(context[key], "Context." .. key .. " is nil") end end; local function dragging(library, ui, uiForResizing, callback) local dragging, dragStartPosition, currentUIPosition, currentUISizeForUIResizing; local eventNameToEnableDrag = "InputBegan"; local function update(input) input = typeof(dragStartPosition) == "Vector2" and Vector2.new(input.Position.X, input.Position.Y) or input.Position; callback(input - dragStartPosition, ui, currentUIPosition, currentUISizeForUIResizing) end; local function setInitialPositionsAndSize(initialDragStartPosition) dragging, library.dragging, dragStartPosition, currentUIPosition = true, true, initialDragStartPosition, ui.Position; if uiForResizing then currentUISizeForUIResizing = uiForResizing.Size end end; local enableDrag = function(input) if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then setInitialPositionsAndSize(input.Position) end end; if ui.ClassName == "TextButton" then eventNameToEnableDrag, enableDrag = "MouseButton1Down", function() setInitialPositionsAndSize(UserInputService:GetMouseLocation()) end end; table.insert(library.Connections, ui[eventNameToEnableDrag]:Connect(enableDrag)); table.insert(library.Connections, UserInputService.TouchMoved:Connect(function(input) if dragging then update(input) end end)); table.insert(library.Connections, UserInputService.InputChanged:Connect(function(input) if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then update(input) end end)); table.insert(library.Connections, UserInputService.InputEnded:Connect(function(input) if dragging and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then dragging, library.dragging = false, false end end)) end; function Utility:draggable(library, uiToEnableDrag) dragging(library, uiToEnableDrag, nil, function(delta, ui, currentUIPosition) self:tween(ui, {Position = UDim2.new(currentUIPosition.X.Scale, currentUIPosition.X.Offset + delta.X, currentUIPosition.Y.Scale, currentUIPosition.Y.Offset + delta.Y)}, 0.15):Play() end) end; function Utility:resizable(library, uiToEnableDrag, uiToResize) dragging(library, uiToEnableDrag, uiToResize, function(delta, ui, currentUIPosition, currentUISizeForUIResizing) self:tween(uiToResize, {Size = UDim2.fromOffset(currentUISizeForUIResizing.X.Offset + delta.X, currentUIPosition and (currentUISizeForUIResizing.Y.Offset + delta.Y) or currentUISizeForUIResizing.Y.Offset)}, 0.15):Play() end) end; return Utility]],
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

	if typeof(isfile) == "function" and typeof(readfile) == "function" then
		if not isfile(localPath) and typeof(request) == "function" then
			local res = request({ Url = moduleUrl, Method = "GET" })
			if res and res.Body and typeof(writefile) == "function" then
				task.wait(0.25)
				pcall(writefile, localPath, res.Body)
			end
		end
		if isfile(localPath) then
			local raw = readfile(localPath)
			local fn = loadstring(raw)
			if fn then
				return fn()
			end
		end
	end

	if typeof(request) == "function" then
		local res = request({ Url = moduleUrl, Method = "GET" })
		if res and res.Body then
			local fn = loadstring(res.Body)
			if fn then
				return fn()
			end
		end
	end

	error("KeliBuild UI: failed to load module " .. tostring(moduleUrl))
end

local Assets = ScreenGui.Assets
local Modules = {
	Dropdown = loadModule("https://raw.githubusercontent.com/tip52/Leny-UI/refs/heads/main/Modules/Dropdown.lua"),
	Toggle = loadModule("https://raw.githubusercontent.com/tip52/Leny-UI/refs/heads/main/Modules/Toggle.lua"),
	Popup = loadModule("https://raw.githubusercontent.com/tip52/Leny-UI/refs/heads/main/Modules/Popup.lua"),
	Slider = loadModule("https://raw.githubusercontent.com/tip52/Leny-UI/refs/heads/main/Modules/Slider.lua"),
	Keybind = loadModule("https://raw.githubusercontent.com/tip52/Leny-UI/refs/heads/main/Modules/Keybind.lua"),
	TextBox = loadModule("https://raw.githubusercontent.com/tip52/Leny-UI/refs/heads/main/Modules/TextBox.lua"),
	Navigation = loadModule("https://raw.githubusercontent.com/tip52/Leny-UI/refs/heads/main/Modules/Navigation.lua"),
	ColorPicker = loadModule("https://raw.githubusercontent.com/tip52/Leny-UI/refs/heads/main/Modules/ColorPicker.lua"),
}

local Utility = loadModule("https://raw.githubusercontent.com/tip52/Leny-UI/refs/heads/main/Modules/Utility.lua")
local Theme = loadModule("https://raw.githubusercontent.com/tip52/Leny-UI/refs/heads/main/Modules/Theme.lua")

-- Redline-inspired defaults for KeliBuild
Theme.PrimaryBackgroundColor = Color3.fromRGB(18, 19, 25)
Theme.SecondaryBackgroundColor = Color3.fromRGB(11, 12, 16)
Theme.TertiaryBackgroundColor = Color3.fromRGB(255, 255, 255)
Theme.TabBackgroundColor = Color3.fromRGB(36, 16, 22)
Theme.PrimaryTextColor = Color3.fromRGB(246, 247, 252)
Theme.SecondaryTextColor = Color3.fromRGB(158, 163, 178)
Theme.PrimaryColor = Color3.fromRGB(228, 28, 46)
Theme.ScrollingBarImageColor = Color3.fromRGB(228, 28, 46)
Theme.Line = Color3.fromRGB(42, 44, 56)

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

-- Tab resizing stuff (fixed touchMoved input parameter)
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

-- Responsive / mobile section layout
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
		createToggle = function(_, opts)
			Library:createToggle(opts, Addon.Inner, scrollingFrame)
		end,
		createSlider = function(_, opts)
			Library:createSlider(opts, Addon.Inner, scrollingFrame)
		end,
		createDropdown = function(_, opts)
			opts = opts or {}
			opts.default = opts.default or {}
			Library:createDropdown(opts, Addon.Inner, scrollingFrame)
		end,
		createPicker = function(_, opts)
			Library:createPicker(opts, Addon.Inner, scrollingFrame, true)
		end,
		createKeybind = function(_, opts)
			Library:createKeybind(opts, Addon.Inner, scrollingFrame)
		end,
		createButton = function(_, opts)
			Library:createButton(opts, Addon.Inner, scrollingFrame)
		end,
		createTextBox = function(_, opts)
			Library:createTextBox(opts, Addon.Inner, scrollingFrame)
		end,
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
		getState = function()
			return Context.state
		end,
		updateState = function(_, opts)
			ToggleObj:updateState(opts)
		end,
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
		showInfo = { Value = function()
			tweenSliderInfoAssets(0)
		end, ExpectedType = "function" },
		dontShowInfo = { Value = function()
			tweenSliderInfoAssets(1)
		end, ExpectedType = "function" },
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
		getValue = function()
			return Context.value
		end,
		updateValue = function(_, opts)
			SliderObj:updateValue(opts)
		end,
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
		getColor = function()
			return ColorPickerContext.color
		end,
		updateColor = function(_, opts)
			ColorPickerObj:updateColor(opts)
		end,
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
				if object.Name == "Section" then
					object.ZIndex = 1
				end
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
			if self.Section then
				self.Section.Parent.ZIndex = 2
			end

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
		tweenDropButtonOn = { Value = function(dropButton)
			tweenDropButton(dropButton, Theme.PrimaryColor, 0)
		end, ExpectedType = "function" },
		tweenDropButtonOff = { Value = function(dropButton)
			tweenDropButton(dropButton, Theme.SecondaryBackgroundColor, 1)
		end, ExpectedType = "function" },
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
		getList = function()
			return Context.list
		end,
		getValue = function()
			return DropdownObj:getValue()
		end,
		updateList = function(_, opts)
			DropdownObj:updateList(opts)
		end,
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
		getKeybind = function()
			return TextButton.Text
		end,
		updateKeybind = function(_, opts)
			KeybindObj:updateKeybind(opts)
		end,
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
		getText = function()
			return Box.Text
		end,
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
