Map<String, dynamic> envConfig = {
  "dev": {
    "ENVIRONMENT_NAME": "dev",
  },
  "qa": {
    "ENVIRONMENT_NAME": "qa",
  },
  "int": {
    "ENVIRONMENT_NAME": "int",
  },
  "uat": {
    "ENVIRONMENT_NAME": "uat",
  },
  "prod": {
    "ENVIRONMENT_NAME": "prod",
  },
};

// Singleton class to manage environment configurations
class Environment {
  // Private constructor for the singleton pattern
  Environment._internal();
  // Single instance of the class
  static final Environment _instance = Environment._internal();
  // Factory constructor to return the single instance
  factory Environment() => _instance;
// Map to store configuration settings
  final Map<String, dynamic> config = {};
// Method to retrieve and set the environment configuration
  Map<String, dynamic> getEnv() {
    // Retrieve the environment name from compile-time constant, defaulting to 'dev'
    const setEnv = String.fromEnvironment('SET_ENV', defaultValue: 'dev');
    String env = setEnv;
    // Add the environment-specific configuration to the config map
    config.addAll(envConfig[env]);
    return config;
  }

// Method to get a configuration value by key
  String getValue(String key) {
    try {
      // If the config map is empty, fetch the environment configuration
      if (config.isEmpty || config == {}) {
        var jsonEnv = getEnv();
        return jsonEnv[key];
      } else {
        return config[key];
      }
    } catch (e) {
      // Return an empty string if the key is not found or any other error occurs
      return '';
    }
  }
}
