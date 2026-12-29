// Prints the sky shader of the mock as a script, so that the page and the mock keep one sky.
const source = require('fs').readFileSync(__dirname + '/../design/mock/fx.js', 'utf8');
const [, shader] = source.match(/gl\.FRAGMENT_SHADER, `([^`]+)`/);
console.log('const SKY = `' + shader + '`;');
