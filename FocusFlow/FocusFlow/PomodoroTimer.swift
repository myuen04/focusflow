//
//  PomodoroTimer.swift
//  FocusFlow
//
//  Created by Rosie Vasquez on 11/16/25.
//

import Foundation
import Observation

enum PomodoroTimerState: String {
    case idle
    case running
    case paused
}

enum PomodoroTimerMode: String { //Timer mode
    case work
    case pause
    
    var title: String {
        switch self{
        case .work:
            return "work"
        case .pause:
            return "break"
        }
    }
} // end of timer mode

@Observable
class PomodoroTimer {
    //timer

    private var _mode: PomodoroTimerMode = .work
    private var _state: PomodoroTimerState = .idle
    
    private var _durationWork: TimeInterval
    private var _durationBreak: TimeInterval
    
    private var _secondsPassed: Int = 0
    private var _fractionPassed: Double = 0
    private var _dateStarted: Date = Date.now
    private var _secondsPassedBeforePause: Int = 0
    
    private var _timer: Timer?
    
    init(workInSeconds: TimeInterval, breakInSeconds: TimeInterval) {
        _durationWork = workInSeconds
        _durationBreak = breakInSeconds
      }
      
      // Computed Properties
      var secondsPassed: Int {
        return _secondsPassed
      }
      var secondsPassedString: String {
        return _formatSeconds(_secondsPassed)
      }
      var secondsLeft: Int {
        Int(_duration) - _secondsPassed
      }
      var secondsLeftString: String {
        return _formatSeconds(secondsLeft)
      }
      var fractionPassed: Double {
        return _fractionPassed
      }
      var fractionLeft: Double {
        1.0 - _fractionPassed
      }
      var state: PomodoroTimerState {
        _state
      }
      var mode: PomodoroTimerMode {
        _mode
      }
      
      private var _duration: TimeInterval {
        if mode == .work {
          return _durationWork
        } else {
          return _durationBreak
        }
      }
    func start() {
        _dateStarted = Date.now
        _secondsPassed = 0
        _fractionPassed = 0
        _state = .running
        _createTimer()
      }
      func resume() {
        _dateStarted = Date.now
        _state = .running
        _createTimer()
      }
      func pause() {
        _secondsPassedBeforePause = _secondsPassed
        _state = .paused
        _killTimer()
      }
      func reset() {
        _secondsPassed = 0
        _fractionPassed = 0
        _secondsPassedBeforePause = 0
        _state = .idle
        _killTimer()
      }
      func skip() {
        if self._mode == .work {
          self._mode = .pause
        } else {
          self._mode = .work
        }
      }

      private func _createTimer() {
        // create timer
        _timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
          self._onTick()
        }
      }

      private func _killTimer() {
        _timer?.invalidate()
        _timer = nil
      }
    private func _onTick() {
        // calculate the seconds since start date
        let secondsSinceStartDate = Date.now.timeIntervalSince(self._dateStarted)
        // add the seconds before paused (if any)
        self._secondsPassed = Int(secondsSinceStartDate) + self._secondsPassedBeforePause
        // calculate fraction
        self._fractionPassed = TimeInterval(self._secondsPassed) / self._duration

        // done? play sound, reset, switch (work->pause->work), reset timer
        if self.secondsLeft == 0 {
          self._fractionPassed = 0
          self.skip() // to switch mode
          self.reset() // also resets timer
        }
      }

      private func _formatSeconds(_ seconds: Int) -> String {
        if seconds <= 0 {
          return "00:00"
        }
        let hh: Int = seconds / 3600
        let mm: Int = (seconds % 3600) / 60
        let ss: Int = seconds % 60
        if hh > 0 {
          return String(format: "%02d:%02d:%02d", hh, mm, ss)
        }
        else {
          return String(format: "%02d:%02d", mm, ss)
        }
      }


    }
    

