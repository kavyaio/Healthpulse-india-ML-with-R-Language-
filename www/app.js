// Short helper to find an HTML element by its ID.
const get = id => document.getElementById(id);

// Navigation uses the address after #. Back and Forward work too.
function changePage() {
  const pages = ['overview', 'lab', 'charts', 'models', 'data'];
  let page = location.hash.slice(1);
  if (!pages.includes(page)) page = 'overview';
  for (const name of pages) get(name).hidden = name !== page;
  for (const link of document.querySelectorAll('nav a')) {
    if (link.hash === '#' + page) link.setAttribute('aria-current', 'page');
    else link.removeAttribute('aria-current');
  }
  window.scrollTo(0, 0);
  $(get(page)).trigger("shown");
  // Shiny recalculates the chart width after the page becomes visible.
  window.dispatchEvent(new Event('resize'));
}
window.addEventListener('hashchange', changePage);
changePage();

// Draw the decorative lines behind the overview heading.
for (let i = 0; i < 18; i++) {
  const path = document.createElementNS('http://www.w3.org/2000/svg', 'path');
  path.setAttribute('d', 'M0 240 C190 ' + (160 + i*10) + ' 280 ' +
    (370 - i*14) + ' 580 ' + (70 + i*8));
  path.setAttribute('opacity', 0.28);
  get('waves').append(path);
}

// Each field starts with its column name and the label shown on screen.
// Number fields also have a minimum, maximum and step.
const questions = {
  diabetes: [
    ['Age', 'Age in years', 18, 80, 1],
    ['BMI', 'BMI', 16, 41.5, 0.1],
    ['ActiveDaysPerWeek', 'Active days per week', 0, 7, 1],
    ['FamilyHistoryDiabetes', 'Family history of diabetes'],
    ['FrequentUrination', 'Frequent urination'],
    ['ExcessiveThirst', 'Excessive thirst']
  ],
  covid: [
    ['Fever', 'Fever'], ['Cough', 'Cough'], ['SoreThroat', 'Sore throat'],
    ['Headache', 'Headache'], ['Fatigue', 'Fatigue']
  ]
};
const form = get('profileForm');
const exercise = get('exercise');
let requestId = 0;
let connected = false;

// Changing an input makes the old prediction invalid.
function clearResult() {
  requestId++;
  get('answer').textContent = 'Complete the profile or load an example, then run the model.';
  get('run').disabled = !connected;
}
function showQuestions() {
  clearResult();
  get('fields').innerHTML = '';
  for (const [name, title, min, max, step] of questions[exercise.value]) {
    const label = document.createElement('label');
    label.textContent = title;
    const field = document.createElement(min === undefined ? 'select' : 'input');
    field.name = name;
    field.required = true;
    if (min === undefined) {
      field.add(new Option('Select', ''));
      field.add(new Option('Yes', '1'));
      field.add(new Option('No', '0'));
    } else {
      field.type = 'number';
      field.min = min;
      field.max = max;
      field.step = step;
      field.placeholder = min + ' to ' + max;
    }
    label.append(field);
    get('fields').append(label);
  }
  const diabetes = exercise.value === 'diabetes';
  // Default to the winner for each exercise.
  get('classifier').value = diabetes ? 'KNN' : 'Forest';
  showModel();
}
function showModel() {
  clearResult();
  const choice = get('classifier');
  const descriptions = {
    Tree: 'A decision tree follows a series of questions to reach a label.',
    Forest: 'Random Forest combines the votes of 200 decision trees.',
    KNN: 'KNN checks nearby examples after scaling the inputs.',
    KNN_PCA: 'PCA combines the scaled inputs into components before KNN looks for neighbours.'
  };
  get('algorithm').textContent = exercise.selectedOptions[0].text + ' · ' + choice.selectedOptions[0].text;
  get('explanation').textContent = descriptions[choice.value];
}
get('classifier').onchange = showModel;
exercise.onchange = showQuestions;
form.oninput = clearResult;
form.onreset = clearResult;
showQuestions();

// These values are fictional. R calculates the result when the user submits.
get('example').onclick = () => {
  const values = exercise.value === 'diabetes' ? [58, 29.5, 2, 1, 1, 0] : [1, 1, 0, 1, 0];
  questions[exercise.value].forEach(([name], i) => form.elements[name].value = values[i]);
  clearResult();
};
get("run").onclick = () => form.requestSubmit();
form.onsubmit = event => {
  event.preventDefault();
  if (!connected) return;
  const values = {};
  for (const [name, value] of new FormData(form)) values[name] = Number(value);
  get('run').disabled = true;
  get('answer').textContent = 'Running the saved model…';
  Shiny.setInputValue('profile', {id: ++requestId, task: exercise.value, method: get("classifier").value, values}, {priority:'event'});
};
Shiny.addCustomMessageHandler('answer', reply => {
  // Ignore a late reply if the visitor has edited the form.
  if (reply.id !== requestId) return;
  get('answer').textContent = reply.label;
  get('run').disabled = false;
});
function connection(online) {
  connected = online;
  get('status').textContent = online ? 'R connected' : 'R disconnected';
  get('status').classList.toggle('online', online);
  clearResult();
}
// Shiny publishes connection events through its built-in browser library.
$(document).on('shiny:connected', () => connection(true));
$(document).on('shiny:disconnected', () => connection(false));

// Keep the chart explanation and the controls in sync.
const readings = {
  bar: '2,114 No and 886 Yes labels. The larger group explains why accuracy alone can be misleading.',
  hist: 'Each bin covers seven years. The largest group contains 355 profiles aged 39–45.',
  pie: 'Of the 3,000 simulated labels, 1,102 are positive (36.73%). These are the original labels.',
  box: 'Median age is 45 for No and 58.5 for Yes. The two age ranges overlap.',
  heat: 'Ignore the diagonal, where each symptom matches itself. Fever and cough have the strongest association at about 0.25.',
  line: 'Each point represents the share of tests reported positive that month. Hover over a point to read its value.',
  reg: 'Above the dashed line means an overestimate. Below means an underestimate. Repeating the previous month had the lowest mean absolute error.'
};
function updateChart() {
  const graph = get('graph').value;
  get('placeBox').hidden = graph !== 'line';
  get('methodBox').hidden = graph !== 'reg';
  get('reading').textContent = readings[graph];
  get('origin').textContent = graph === 'line' ? 'Government data · May 2020 to January 2021 · Positive tests (%)'
    : graph === 'reg' ? 'Historical test · December 2020 and January 2021 · 70 state-month observations'
    : 'Synthetic data · 3,000 fictional profiles';
}
get('graph').onchange = updateChart;
updateChart();

function setChoice(id, value) {
  get(id).value = value;
  get(id).dispatchEvent(new Event('change', {bubbles:true}));
}
get('goLine').onclick = () => {
  setChoice('place', get('region').value);
  setChoice('graph', 'line');
};
get('goModel').onclick = () => setChoice('task', exercise.value);

function updateData() {
  const dataset = get('dataset').value;
  get('covidBox').hidden = dataset !== 'covid';
  get('screenBox').hidden = get('partialBox').hidden = dataset !== 'screening';
  get('aboutData').textContent = {
    profiles:'First 10 of 3,000 fictional profiles. The CSV contains all profiles.',
    covid:'Monthly percentage of positive tests from May 2020 to January 2021.',
    screening:'Counts by financial year. FY 2025–26 covers only part of the year. Compare complete years separately.'
  }[dataset];
}
get('dataset').onchange = updateData;
updateData();
document.querySelector("details").ontoggle = event => {
  if (event.target.open) $(event.target).trigger("shown");
};
