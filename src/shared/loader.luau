
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local log4rblx = require(ReplicatedStorage.Shared.log4rblx)
local logger = require(ReplicatedStorage.Shared.logger)
local types = require(ReplicatedStorage.Shared.rbus.types)


local info, trace, warn, debug, error, format = log4rblx.info, log4rblx.trace, log4rblx.warn, log4rblx.debug, log4rblx.error, log4rblx.format

type rbus_interface_builder =  types.rbus_interface_builder

local loader = {}
loader.__index = loader

local function collect_modules(folder: Instance,list: {ModuleScript})
    for _, child in folder:GetChildren() do
        if child:IsA("ModuleScript") then
            table.insert(list,child)
        elseif child:IsA("Folder") then
            collect_modules(child,list)
        end
    end
end


-- shared, reset before using
local finished = 0

local function do_load(i: number, mod: ModuleScript, errors: {}, interfaces: {})
    local ok, result = pcall(require,mod)
    if not ok then
        errors[#errors+1] = `error requiring {mod:GetFullName()}: {result}`
    elseif typeof(result) ~= "table" then
        errors[#errors+1] = `module {mod:GetFullName()} must return a table`
    elseif typeof(result.name) ~= "string" then
        errors[#errors+1] = `module {mod:GetFullName()} does not have .name`
    elseif typeof(result.builder) ~= "table" then
        error[#errors+1] = `module {mod:GetFullName()} does not have .builder`
    else
        debug(format("loaded {}",mod:GetFullName()))
        interfaces[i] = result
    end

    finished += 1
end

local function do_build(i: number, interface: any, errors: {}, built: {})
    local ok, iface = pcall(function()
        return interface.builder:build()
    end)

    if not ok then
        errors[#errors+1] = `error building interface {interface.name}: {iface}`
    else
        built[i] = { name = interface.name, iface = iface}
    end

    debug(format("built {}",interface.name))

    finished += 1
end

local function load_interfaces(modules: {ModuleScript})
    local interfaces = {}
    local errors = {}

    finished = 0
    local total = #modules

    trace("loading")
    for i, mod in modules do
        task.spawn(
            do_load, i, mod, errors, interfaces
        )
    end

    while finished < total do
        task.wait()
    end

    trace("finsihed loading")

    if #errors > 0 then
        error(table.concat(errors,"\n"))
    end

    return interfaces
end

local function build_interfaces(interfaces: {any})
    local built = {}
    local errors = {}
    finished = 0
    local total = #interfaces

    trace("building")
    for i, interface in interfaces do
        task.spawn(
            do_build, i, interface, errors, built
        )
    end

    while finished < total do
        task.wait()
    end

    if #errors > 0 then
        error(table.concat(errors, "\n"))
    end

    return built
end

local function mod_loader(folder: Folder)
    local modules = {}
    collect_modules(folder, modules)

    debug(format("loading modules from {}",folder:GetFullName()))
    local loaded = load_interfaces(modules)
    debug("done")

    debug(format("building interfaces"))
    local built = build_interfaces(loaded)
    debug("done")

    return built
end

return mod_loader
