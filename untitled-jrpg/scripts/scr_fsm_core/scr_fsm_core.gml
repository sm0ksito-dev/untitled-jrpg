#region CONSTRUCTORS: FSM Core

/// @desc Estado base polimórfico para una máquina de estados finitos.
/// @note Hereda con `: State(_state_id) constructor` para estados concretos y sobrescribe solo los ganchos necesarios.
/// @param {Any} _state_id Identificador único del estado (idealmente un miembro de enum).
function State(_state_id) constructor {

    // {Any} Identificador original del estado.
    state_id = _state_id;

    /// @desc Se ejecuta una sola vez al entrar en este estado.
    /// @param {Id.Instance, Struct} _owner Entidad dueña de la máquina de estados.
    /// @param {Any} [_enter_data] Datos opcionales inyectados durante la transición (ej. struct de un Arte de combate).
    static on_enter = function(_owner, _enter_data = undefined) {};

    /// @desc Se ejecuta cada frame mientras este estado esté activo.
    /// @param {Id.Instance, Struct} _owner Entidad dueña de la máquina de estados.
    static on_step = function(_owner) {};

    /// @desc Se ejecuta en el evento Draw mientras este estado esté activo.
    /// @param {Id.Instance, Struct} _owner Entidad dueña de la máquina de estados.
    static on_draw = function(_owner) {};

    /// @desc Se ejecuta una sola vez al abandonar este estado (limpieza de banderas, timers o efectos).
    /// @param {Id.Instance, Struct} _owner Entidad dueña de la máquina de estados.
    static on_exit = function(_owner) {};
}

/// @desc Máquina de estados finitos genérica con protección anti-reentrancia y ciclo de vida seguro.
/// @note Recuerda llamar a destroy() en el evento Clean Up o Destroy del objeto dueño para ejecutar on_exit y liberar referencias.
/// @param {Id.Instance, Struct} _owner Instancia o struct que posee y es controlado por esta FSM.
function StateMachine(_owner) constructor {

    // {Id.Instance, Struct} Entidad dueña de la FSM.
    owner = _owner;

    // {Struct} Diccionario clave string(_state_id) -> instancia de State.
    states = {};

    // {Struct.State, Undefined} Referencia al estado activo actual.
    current_state = undefined;

    // {String, Undefined} Clave string del estado activo actual.
    current_state_id = undefined;

    // {String, Undefined} Clave string del estado inmediatamente anterior.
    previous_state_id = undefined;

    // {Bool} Guardia contra transiciones anidadas o re-entrantes durante change_state().
    is_transitioning = false;

    // {Bool} Marca si la FSM ya fue destruida para bloquear operaciones posteriores.
    is_destroyed = false;

    #region PUBLIC API

    /// @desc Registra una instancia de estado bajo su identificador único.
    /// @param {Any} _state_id Identificador del estado (ej. COMBAT_STATE.IDLE).
    /// @param {Struct.State} _state_instance Instancia de State o constructor hijo.
    static add_state = function(_state_id, _state_instance) {
        if (is_destroyed) {
            show_debug_message($"[StateMachine] Advertencia en add_state: fsm está destruida esperando a ser eliminada por el GC.");
            return;
        }

        if (is_undefined(_state_id)) {
            show_debug_message($"[StateMachine] Error en add_state: {_state_id} no está definido como '_state_id'.");
            return;
        }

        if (!is_struct(_state_instance)) {
            show_debug_message($"[StateMachine] Error en add_state: {_state_instance} no es un estado válido ni struct.");
            return;
        }

        var _state_key = string(_state_id);

        if (variable_struct_exists(states, _state_key)) {
            show_debug_message($"[StateMachine] Error en add_state: {_state_instance} ya está registrado.");
            return;
        }

        states[$ _state_key] = _state_instance;
    };

    /// @desc Transiciona hacia un estado registrado, ejecutando on_exit del anterior y on_enter del nuevo.
    /// @param {Any} _new_state_id Identificador del estado destino.
    /// @param {Any} [_enter_data] Payload opcional pasado al on_enter del nuevo estado.
    /// @param {Bool} [_force_restart] Si es true, permite reiniciar el estado aunque ya se encuentre activo.
    static change_state = function(_new_state_id, _enter_data = undefined, _force_restart = false) {
        if (is_destroyed) {
            show_debug_message($"[StateMachine] Advertencia en change_state: fsm está destruida esperando a ser eliminada por el GC.");
            return;
        }

        if (is_transitioning) {
            show_debug_message($"[StateMachine] Aviso en change_state: estado de {owner} se encuentra en transición.");
            return;
        }

        is_transitioning = true;

        var _new_state_key = string(_new_state_id);

        if (!variable_struct_exists(states, _new_state_key)) {
            show_debug_message($"[StateMachine] Error en change_state: {_new_state_key} no está registrado en los estados de {owner}.");
            is_transitioning = false;
            return;
        }

        if (_new_state_key == current_state_id && !_force_restart) {
            show_debug_message($"[StateMachine] Aviso en change_state: Se omite {_new_state_key} debido a que se encuentra activo y _force_restart: {_force_restart}.");
            is_transitioning = false;
            return;
        }

        try {
            if (!is_undefined(current_state) && variable_struct_exists(states, current_state_id)) {
                current_state.on_exit(owner);
            }

            previous_state_id = current_state_id;
            current_state_id = _new_state_key;
            current_state = states[$ _new_state_key];

            current_state.on_enter(owner, _enter_data);
        } finally {
            is_transitioning = false;
        }
    };

    /// @desc Avanza la lógica del estado activo en el evento Step.
    static update = function() {
        if (is_destroyed) {
            show_debug_message($"[StateMachine] Advertencia en update: fsm está destruida esperando a ser eliminada por el GC.");
            return;
        }

        if (!is_undefined(current_state)) {
            current_state.on_step(owner);
        }
    };

    /// @desc Ejecuta el dibujado del estado activo en el evento Draw.
    static draw = function() {
        if (is_destroyed) {
            show_debug_message($"[StateMachine] Advertencia en draw: fsm está destruida esperando a ser eliminada por el GC.");
            return;
        }

        if (!is_undefined(current_state)) {
            current_state.on_draw(owner);
        }
    };

    /// @desc Cierra el estado activo de forma limpia y libera referencias para facilitar la recolección de basura.
    static destroy = function() {
        if (is_destroyed) {
            show_debug_message($"[StateMachine] Advertencia en destroy: fsm está destruida esperando a ser eliminada por el GC.");
            return;
        }

        if (!is_undefined(current_state) && variable_struct_exists(states, current_state_id)) {
            current_state.on_exit(owner);
        }

        current_state = undefined;
        current_state_id = undefined;
        previous_state_id = undefined;
        owner = undefined;
        states = undefined;

        is_destroyed = true;
    };

    /// @desc Devuelve el identificador del estado activo actual.
    /// @return {String, Undefined}
    static get_state_id = function() {
        if (is_destroyed) {
            show_debug_message($"[StateMachine] Advertencia en get_state_id: fsm está destruida esperando a ser eliminada por el GC.");
            return undefined;
        }

        return current_state_id;
    };

    /// @desc Devuelve el identificador del estado anterior.
    /// @return {String, Undefined}
    static get_previous_state_id = function() {
        if (is_destroyed) {
            show_debug_message($"[StateMachine] Advertencia en get_previous_state_id: fsm está destruida esperando a ser eliminada por el GC.");
            return undefined;
        }

        return previous_state_id;
    };

    #endregion
}
#endregion