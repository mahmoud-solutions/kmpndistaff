import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import 'location_service.dart';
import 'picked_location.dart';

enum LocationPickerNotice { none, notFound, serviceOff, denied, deniedForever, failed }

class LocationPickerState extends Equatable {
  const LocationPickerState({
    required this.center,
    this.label,
    this.isResolving = false,
    this.isLocating = false,
    this.isSearching = false,
    this.notice = LocationPickerNotice.none,
    this.noticeCount = 0,
  });

  final LatLng center;
  final String? label;
  final bool isResolving;
  final bool isLocating;
  final bool isSearching;
  final LocationPickerNotice notice;
  final int noticeCount;

  LocationPickerState copyWith({
    LatLng? center,
    String? label,
    bool clearLabel = false,
    bool? isResolving,
    bool? isLocating,
    bool? isSearching,
    LocationPickerNotice? notice,
  }) =>
      LocationPickerState(
        center: center ?? this.center,
        label: clearLabel ? null : (label ?? this.label),
        isResolving: isResolving ?? this.isResolving,
        isLocating: isLocating ?? this.isLocating,
        isSearching: isSearching ?? this.isSearching,
        notice: notice ?? this.notice,
        noticeCount: notice == null ? noticeCount : noticeCount + 1,
      );

  @override
  List<Object?> get props =>
      [center, label, isResolving, isLocating, isSearching, notice, noticeCount];
}

class LocationPickerCubit extends Cubit<LocationPickerState> {
  LocationPickerCubit({PickedLocation? initial})
      : super(LocationPickerState(
          center: initial == null
              ? fallbackCenter
              : LatLng(initial.latitude, initial.longitude),
          label: initial?.label,
        )) {
    if (initial == null) unawaited(useCurrentLocation());
  }

  static const LatLng fallbackCenter = LatLng(30.0444, 31.2357);
  static const double zoom = 17;

  final TextEditingController searchController = TextEditingController();
  GoogleMapController? _map;
  late LatLng _center = state.center;
  int _resolveTicket = 0;

  void attachMap(GoogleMapController controller) => _map = controller;

  void onCameraMove(CameraPosition position) {
    _center = position.target;
    if (!state.isResolving) emit(state.copyWith(isResolving: true));
  }

  Future<void> onCameraIdle() => _resolveLabel(_center);

  Future<void> useCurrentLocation() async {
    if (state.isLocating) return;
    emit(state.copyWith(isLocating: true));
    final (outcome, position) = await LocationService.current();
    if (isClosed) return;
    if (position == null) {
      emit(state.copyWith(
        isLocating: false,
        notice: switch (outcome) {
          CurrentLocationOutcome.serviceOff => LocationPickerNotice.serviceOff,
          CurrentLocationOutcome.denied => LocationPickerNotice.denied,
          CurrentLocationOutcome.deniedForever =>
            LocationPickerNotice.deniedForever,
          _ => LocationPickerNotice.failed,
        },
      ));
      return;
    }
    emit(state.copyWith(isLocating: false));
    await _moveTo(LatLng(position.latitude, position.longitude));
  }

  Future<void> search() async {
    final query = searchController.text;
    if (query.trim().isEmpty || state.isSearching) return;
    emit(state.copyWith(isSearching: true));
    final found = await LocationService.search(query);
    if (isClosed) return;
    if (found == null) {
      emit(state.copyWith(
          isSearching: false, notice: LocationPickerNotice.notFound));
      return;
    }
    emit(state.copyWith(isSearching: false));
    await _moveTo(LatLng(found.$1, found.$2));
  }

  Future<void> _moveTo(LatLng target) async {
    _center = target;
    emit(state.copyWith(center: target, clearLabel: true));
    final map = _map;
    if (map != null) {
      await map.animateCamera(CameraUpdate.newLatLngZoom(target, zoom));
    }
    await _resolveLabel(target);
  }

  Future<void> _resolveLabel(LatLng target) async {
    final ticket = ++_resolveTicket;
    emit(state.copyWith(isResolving: true));
    final label = await LocationService.addressOf(
        target.latitude, target.longitude);
    if (isClosed || ticket != _resolveTicket) return;
    emit(state.copyWith(
        center: target, isResolving: false, label: label, clearLabel: label == null));
  }

  PickedLocation picked(String fallbackLabel) => PickedLocation(
        latitude: _center.latitude,
        longitude: _center.longitude,
        label: state.label ?? fallbackLabel,
      );

  @override
  Future<void> close() {
    searchController.dispose();
    _map?.dispose();
    return super.close();
  }
}
