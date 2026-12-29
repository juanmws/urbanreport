const app = require('./app');
const config = require('./config');

app.listen(config.PORT, () => {
  console.log(`UrbanReport API escuchando en http://localhost:${config.PORT}`);
});
