// lib/models/pronunciation_assessment.dart
class PronunciationAssessment {
  final int? id;
  final String referenceText; 
  final String recordingPath; 
  final int overallScore; 
  final String detailedFeedback; 
  final String assessmentDate; 
  final String standardAudioPath; 

  PronunciationAssessment({
    this.id,
    required this.referenceText,
    required this.recordingPath,
    required this.overallScore,
    required this.detailedFeedback,
    required this.assessmentDate,
    required this.standardAudioPath,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'referenceText': referenceText,
      'recordingPath': recordingPath,
      'overallScore': overallScore,
      'detailedFeedback': detailedFeedback,
      'assessmentDate': assessmentDate,
      'standardAudioPath': standardAudioPath,
    };
  }
}