// lib/utils/validators.dart
class Validators {
  static String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter an email';
    }
    
    final emailRegExp = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegExp.hasMatch(value)) {
      return 'Please enter a valid email';
    }
    
    return null;
  }
  
  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter a password';
    }
    
    if (value.length < 6) {
      return 'Password must be at least 6 characters';
    }
    
    return null;
  }
  
  static String? validateName(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter a name';
    }
    
    return null;
  }
  
  static String? validateStudentId(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter a student ID';
    }
    
    return null;
  }
  
  static String? validateEventTitle(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter an event title';
    }
    
    return null;
  }
  
  static String? validateEventDescription(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter an event description';
    }
    
    return null;
  }
  
  static String? validateEventLocation(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter an event location';
    }
    
    return null;
  }
  
  static String? validateEventDate(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter an event date';
    }
    
    return null;
  }
  
  static String? validateEventTime(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter an event time';
    }
    
    return null;
  }
  
  static String? validateMaxParticipants(String? value) {
    if (value == null || value.isEmpty) {
      return null; // Optional field
    }
    
    final intValue = int.tryParse(value);
    if (intValue == null) {
      return 'Please enter a valid number';
    }
    
    if (intValue <= 0) {
      return 'Please enter a positive number';
    }
    
    return null;
  }
}