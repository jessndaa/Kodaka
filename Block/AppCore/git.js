/**
 * Created by Jessy NDAYA on 11/12/2017.
 *
 * Shared workspace: mirrors the changes between several computers through a
 * socket.io server. Disabled unless the page is opened with the address of the
 * server, for example index.html?sync=http://192.168.173.1:6687
 */
(function() {
    var server = new URLSearchParams(location.search).get('sync');
    if (!server) return;

    var script = document.createElement('script');
    script.src = server + '/socket.io/socket.io.js';
    script.onload = function() {
        var socket = io(server);

        // Convert JSON back into an event, then execute it.
        function onWorkSpaceChange(event) {
            if (event.type === Blockly.Events.UI) {
                return;  // Don't mirror UI events.
            }
            // Convert event to JSON.  it could  be transmitted a cross computer.
            socket.emit('wschange', event.toJson());
        }

        workSpace.addChangeListener(onWorkSpaceChange);
        socket.on('modify', function(data) {
            workSpace.removeChangeListener(onWorkSpaceChange);
            Blockly.Events.fromJson(data, workSpace).run(true);
            socket.emit('data_sent');
        });
        socket.on('data_sent', function() {
            workSpace.addChangeListener(onWorkSpaceChange);
        });
    };
    script.onerror = function() {
        console.warn('Kodaka: serveur de partage injoignable: ' + server);
    };
    document.head.appendChild(script);
})();
