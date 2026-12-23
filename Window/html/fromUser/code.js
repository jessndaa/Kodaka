/**
 * Created by Dieudonné on 10/23/2017.
 */

function run(code) {
    try {
        eval(code)
    } catch (e) {
        alert("Erreur : " + e.message)
    }
}
