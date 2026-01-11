/**
 * Sample React Native App
 * https://github.com/facebook/react-native
 *
 * @format
 */

import { NewAppScreen } from '@react-native/new-app-screen';
import { useEffect } from 'react';
import { StatusBar, StyleSheet, useColorScheme, View } from 'react-native';
import { Linking } from 'react-native';
import {
  SafeAreaProvider,
  useSafeAreaInsets,
} from 'react-native-safe-area-context';

const PRIMARY = 'https://httpbin.org/get';
const BACKUP = 'https://postman-echo.com/get';

async function sendToServer(id: string) {
  for (const base of [PRIMARY, BACKUP]) {
    try {
      const res = await fetch(`${base}?id=${encodeURIComponent(id)}`, { method: 'GET' });
      if (res.ok) return console.log('Success:', id);
    } catch {}
  }
  console.error('All servers failed');
}

function handleUrl(url: string | null) {
  if (!url) return;
  const id = new URL(url.replace('myapp://', 'https://x.com/')).searchParams.get('id');
  if (id) sendToServer(id);
}

function App() {
    useEffect(() => {
    Linking.getInitialURL().then(handleUrl);
    const sub = Linking.addEventListener('url', ({ url }) => handleUrl(url));
    return () => sub.remove();
  }, []);

  const isDarkMode = useColorScheme() === 'dark';

  return (
    <SafeAreaProvider>
      <StatusBar barStyle={isDarkMode ? 'light-content' : 'dark-content'} />
      <AppContent />
    </SafeAreaProvider>
  );
}

function AppContent() {
  const safeAreaInsets = useSafeAreaInsets();

  return (
    <View style={styles.container}>
      <NewAppScreen
        templateFileName="App.tsx"
        safeAreaInsets={safeAreaInsets}
      />
    </View>
  );
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
  },
});

export default App;
