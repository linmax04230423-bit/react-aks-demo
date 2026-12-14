const config = window.APP_CONFIG ?? {};

const rows = [
  ['Environment', config.APP_ENV, 'APP_ENV from the DEMO_<ENV> variable group'],
  ['API base path', config.API_BASE_PATH, 'DEMO_API_BASE_PATH'],
  ['Build', config.BUILD_ID, 'Build.BuildId, also the image tag'],
  ['Secret set', config.SECRET_SET ? 'yes' : 'no', 'DEMO_SECRET, through a Kubernetes Secret'],
];

export default function App() {
  return (
    <main>
      <h1>{config.GREETING ?? 'Hello'}</h1>
      <p>
        These values come from Azure DevOps variable groups. The pipeline writes them into the
        Kubernetes manifests, and the container turns them into <code>config.js</code> at start-up.
      </p>
      <table>
        <thead>
          <tr>
            <th>Setting</th>
            <th>Value</th>
            <th>Source</th>
          </tr>
        </thead>
        <tbody>
          {rows.map(([label, value, source]) => (
            <tr key={label}>
              <td>{label}</td>
              <td>
                <code>{value ?? '(not set)'}</code>
              </td>
              <td>{source}</td>
            </tr>
          ))}
        </tbody>
      </table>
    </main>
  );
}
